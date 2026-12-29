<?php

declare(strict_types=1);

namespace App\Shop;

use App\Entity\Catalog\CatalogMachine;
use App\Entity\Customer\Customer;
use App\Entity\Fitment\MachineVariant;
use App\Entity\Product\Product;
use App\Entity\Shop\CustomerMachine;
use App\Fitment\FitmentFinder;
use App\Fitment\FitResult;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Customer\Context\CustomerContextInterface;
use Symfony\Component\HttpFoundation\RequestStack;

/**
 * "Moje maszyny": maszyny klienta (konto - w bazie, gosc - w sesji) i sprawdzanie, czy czesc do nich pasuje.
 *
 * Dopasowanie liczy FitmentFinder na podstawie powiazan potwierdzonych przez specjaliste.
 * Maszyna wpisana recznie (bez wariantu) nigdy nie dostaje "Pasuje".
 */
final class Garage
{
    private const SESSION_KEY = 'agrosello_garage';
    private const ACTIVE_KEY = 'agrosello_garage_active';
    private const MAX_MACHINES = 20;

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly CustomerContextInterface $customerContext,
        private readonly RequestStack $requestStack,
        private readonly FitmentFinder $finder,
    ) {
    }

    /**
     * Maszyny klienta jako proste tablice (wspolny format dla konta i goscia).
     *
     * @return list<array{key: string, name: string, label: string, year: ?int, serial: ?string, machine: ?CatalogMachine, variant: ?MachineVariant}>
     */
    public function machines(): array
    {
        $customer = $this->customer();
        if (null !== $customer) {
            return array_map(fn (CustomerMachine $m): array => [
                'key' => 'c' . $m->getId(),
                'name' => $m->getName(),
                'label' => $m->getDisplayName(),
                'year' => $m->getYear(),
                'serial' => $m->getSerialNumber(),
                'machine' => $m->getVariant()?->getCatalogMachine() ?? $m->getCatalogMachine(),
                'variant' => $m->getVariant(),
            ], $customer->getMachines()->getValues());
        }

        $result = [];
        foreach ($this->sessionMachines() as $key => $row) {
            $variant = $this->rowVariant($row);
            $machine = $variant?->getCatalogMachine();
            $label = $row['label'] ?? ($row['name'] . (null !== $row['year'] ? ' (' . $row['year'] . ')' : ''));
            $result[] = ['key' => (string) $key, 'name' => $row['name'], 'label' => $label, 'year' => $row['year'], 'serial' => $row['serial'], 'machine' => $machine, 'variant' => $variant];
        }

        return $result;
    }

    public function isGuest(): bool
    {
        return null === $this->customer();
    }

    public function add(string $name, ?MachineVariant $variant, ?int $year, ?string $serial, ?string $label): void
    {
        $name = mb_substr(trim($name), 0, 120);
        if (null !== $variant) {
            $name = $variant->getFullName();
        }
        if ('' === $name || count($this->machines()) >= self::MAX_MACHINES) {
            return;
        }

        $customer = $this->customer();
        if (null !== $customer) {
            $entity = new CustomerMachine($name, $variant?->getCatalogMachine());
            $entity->setVariant($variant);
            $entity->setYear($year);
            $entity->setSerialNumber(null !== $serial ? mb_substr($serial, 0, 60) : null);
            $entity->setLabel(null !== $label ? mb_substr($label, 0, 120) : null);
            $customer->addMachine($entity);
            $this->entityManager->flush();
            $this->setActive('c' . $entity->getId());

            return;
        }

        $rows = $this->sessionMachines();
        $key = 'g' . bin2hex(random_bytes(4));
        $rows[$key] = [
            'name' => $name,
            'variant' => $variant?->getId(),
            'year' => null !== $year && $year >= 1900 && $year <= 2100 ? $year : null,
            'serial' => null !== $serial && '' !== trim($serial) ? mb_substr(trim($serial), 0, 60) : null,
            'label' => null !== $label && '' !== trim($label) ? mb_substr(trim($label), 0, 120) : null,
        ];
        $this->session()?->set(self::SESSION_KEY, $rows);
        $this->setActive($key);
    }

    public function remove(string $key): void
    {
        $customer = $this->customer();
        if (null !== $customer) {
            foreach ($customer->getMachines() as $machine) {
                if ('c' . $machine->getId() === $key) {
                    $customer->removeMachine($machine);
                }
            }
            $this->entityManager->flush();
        } else {
            $rows = $this->sessionMachines();
            unset($rows[$key]);
            $this->session()?->set(self::SESSION_KEY, $rows);
        }

        if ($this->activeKey() === $key) {
            $this->session()?->remove(self::ACTIVE_KEY);
        }
    }

    /** Przenosi maszyny goscia na konto po zalogowaniu. */
    public function mergeGuestMachinesInto(Customer $customer): void
    {
        $rows = $this->sessionMachines();
        if ([] === $rows) {
            return;
        }
        foreach ($rows as $row) {
            $variant = $this->rowVariant($row);
            $exists = $customer->getMachines()->exists(static fn ($k, CustomerMachine $m): bool => $m->getName() === $row['name'] && $m->getYear() === $row['year']);
            if ($exists) {
                continue;
            }
            $entity = new CustomerMachine($row['name'], $variant?->getCatalogMachine());
            $entity->setVariant($variant);
            $entity->setYear($row['year']);
            $entity->setSerialNumber($row['serial']);
            $entity->setLabel($row['label']);
            $customer->addMachine($entity);
        }
        $this->entityManager->flush();
        $this->session()?->remove(self::SESSION_KEY);
        $this->session()?->remove(self::ACTIVE_KEY);
    }

    public function setActive(string $key): void
    {
        $this->session()?->set(self::ACTIVE_KEY, $key);
    }

    /** Wybrana maszyna (domyslnie pierwsza). */
    public function active(): ?array
    {
        $machines = $this->machines();
        if ([] === $machines) {
            return null;
        }
        $key = $this->activeKey();
        foreach ($machines as $machine) {
            if ($machine['key'] === $key) {
                return $machine;
            }
        }

        return $machines[0];
    }

    /** Wybiera maszyne; te sama (wariant i rocznik) tylko przelacza zamiast dodawac drugi raz. */
    public function choose(MachineVariant $variant, ?int $year = null): void
    {
        foreach ($this->machines() as $machine) {
            if ($machine['variant'] === $variant && (null === $year || $machine['year'] === $year)) {
                $this->setActive($machine['key']);

                return;
            }
        }
        $this->add('', $variant, $year, null, null);
    }

    public function fit(Product $product): ?FitResult
    {
        $active = $this->active();

        return null === $active ? null : $this->finder->check($product, $active['variant'], $active['year']);
    }

    /** @param array<string, mixed> $row */
    private function rowVariant(array $row): ?MachineVariant
    {
        // Sesje sprzed wprowadzenia wariantow nie maja tego klucza.
        $id = $row['variant'] ?? null;

        return null !== $id ? $this->entityManager->find(MachineVariant::class, $id) : null;
    }

    private function customer(): ?Customer
    {
        $customer = $this->customerContext->getCustomer();

        return $customer instanceof Customer && null !== $customer->getUser() ? $customer : null;
    }

    /** @return array<string, array{name: string, variant?: ?int, year: ?int, serial: ?string, label: ?string}> */
    private function sessionMachines(): array
    {
        $rows = $this->session()?->get(self::SESSION_KEY, []);

        return is_array($rows) ? $rows : [];
    }

    private function activeKey(): ?string
    {
        $key = $this->session()?->get(self::ACTIVE_KEY);

        return is_string($key) ? $key : null;
    }

    private function session(): ?\Symfony\Component\HttpFoundation\Session\SessionInterface
    {
        $request = $this->requestStack->getMainRequest();

        return null !== $request && $request->hasSession() ? $request->getSession() : null;
    }
}
