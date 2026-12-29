<?php

declare(strict_types=1);

namespace App\Entity\Customer;

use App\Entity\Shop\CustomerMachine;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;
use Sylius\Component\Core\Model\Customer as BaseCustomer;

#[ORM\Entity]
#[ORM\Table(name: 'sylius_customer')]
class Customer extends BaseCustomer
{
    /** NIP firmy (10 cyfr, bez kresek). */
    #[ORM\Column(name: 'company_nip', length: 10, nullable: true)]
    private ?string $companyNip = null;

    #[ORM\Column(name: 'company_name', length: 255, nullable: true)]
    private ?string $companyName = null;

    /** Wniosek o konto firmowe czeka na decyzje sklepu. */
    #[ORM\Column(name: 'b2b_requested_at', type: 'datetime_immutable', nullable: true)]
    private ?\DateTimeImmutable $b2bRequestedAt = null;

    /** Termin platnosci przelewem odroczonym (dni). Null = brak odroczonej platnosci. */
    #[ORM\Column(name: 'payment_term_days', type: 'smallint', nullable: true)]
    private ?int $paymentTermDays = null;

    /** Limit kupiecki w groszach. */
    #[ORM\Column(name: 'credit_limit', nullable: true)]
    private ?int $creditLimit = null;

    /** @var Collection<int, CustomerMachine> */
    #[ORM\OneToMany(targetEntity: CustomerMachine::class, mappedBy: 'customer', cascade: ['persist'], orphanRemoval: true)]
    #[ORM\OrderBy(['createdAt' => 'ASC'])]
    private Collection $machines;

    public function __construct()
    {
        parent::__construct();
        $this->machines = new ArrayCollection();
    }

    public function getCompanyNip(): ?string { return $this->companyNip; }
    public function setCompanyNip(?string $nip): void
    {
        $nip = null !== $nip ? preg_replace('/\D/', '', $nip) : null;
        $this->companyNip = '' === $nip ? null : $nip;
    }
    public function getCompanyName(): ?string { return $this->companyName; }
    public function setCompanyName(?string $name): void { $this->companyName = null !== $name && '' !== trim($name) ? trim($name) : null; }
    public function getB2bRequestedAt(): ?\DateTimeImmutable { return $this->b2bRequestedAt; }
    public function setB2bRequestedAt(?\DateTimeImmutable $at): void { $this->b2bRequestedAt = $at; }
    public function getPaymentTermDays(): ?int { return $this->paymentTermDays; }
    public function setPaymentTermDays(?int $days): void { $this->paymentTermDays = null !== $days && $days > 0 ? min(120, $days) : null; }
    public function getCreditLimit(): ?int { return $this->creditLimit; }
    public function setCreditLimit(?int $limit): void { $this->creditLimit = null !== $limit && $limit > 0 ? $limit : null; }

    public function isBusiness(): bool
    {
        return null !== $this->companyNip && null !== $this->getGroup();
    }

    /** @return Collection<int, CustomerMachine> */
    public function getMachines(): Collection { return $this->machines; }

    public function addMachine(CustomerMachine $machine): void
    {
        if (!$this->machines->contains($machine)) {
            $machine->setCustomer($this);
            $this->machines->add($machine);
        }
    }

    public function removeMachine(CustomerMachine $machine): void { $this->machines->removeElement($machine); }
}
