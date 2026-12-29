<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Catalog\CatalogMachine;
use App\Entity\Customer\Customer;
use App\Entity\Fitment\MachineVariant;
use Doctrine\ORM\Mapping as ORM;

/** Maszyna w "garazu" klienta - pozwala filtrowac i oznaczac czesci, ktore do niej pasuja. */
#[ORM\Entity]
#[ORM\Table(name: 'app_customer_machine')]
class CustomerMachine
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Customer::class, inversedBy: 'machines')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private ?Customer $customer = null;

    /** Maszyna z katalogow (jesli jest), inaczej tylko nazwa wpisana przez klienta. */
    #[ORM\ManyToOne(targetEntity: CatalogMachine::class)]
    #[ORM\JoinColumn(name: 'catalog_machine_id', nullable: true, onDelete: 'SET NULL')]
    private ?CatalogMachine $catalogMachine = null;

    /** Dokladny wariant (marka + model + silnik) - na nim opiera sie dopasowanie czesci. */
    #[ORM\ManyToOne(targetEntity: MachineVariant::class)]
    #[ORM\JoinColumn(name: 'variant_id', nullable: true, onDelete: 'SET NULL')]
    private ?MachineVariant $variant = null;

    #[ORM\Column(length: 120)]
    private string $name;

    /** Wlasna nazwa, np. "MTZ od sasiada" albo "Kowalski - warsztat". */
    #[ORM\Column(length: 120, nullable: true)]
    private ?string $label = null;

    #[ORM\Column(type: 'smallint', nullable: true)]
    private ?int $year = null;

    #[ORM\Column(name: 'serial_number', length: 60, nullable: true)]
    private ?string $serialNumber = null;

    #[ORM\Column(name: 'created_at', type: 'datetime_immutable')]
    private \DateTimeImmutable $createdAt;

    public function __construct(string $name, ?CatalogMachine $catalogMachine = null)
    {
        $this->name = $name;
        $this->catalogMachine = $catalogMachine;
        $this->createdAt = new \DateTimeImmutable();
    }

    public function getId(): ?int { return $this->id; }
    public function getCustomer(): ?Customer { return $this->customer; }
    public function setCustomer(?Customer $customer): void { $this->customer = $customer; }
    public function getCatalogMachine(): ?CatalogMachine { return $this->catalogMachine; }
    public function setCatalogMachine(?CatalogMachine $machine): void { $this->catalogMachine = $machine; }
    public function getVariant(): ?MachineVariant { return $this->variant; }
    public function setVariant(?MachineVariant $variant): void { $this->variant = $variant; }
    public function getName(): string { return $this->name; }
    public function setName(string $name): void { $this->name = $name; }
    public function getLabel(): ?string { return $this->label; }
    public function setLabel(?string $label): void { $this->label = null !== $label && '' !== trim($label) ? trim($label) : null; }
    public function getYear(): ?int { return $this->year; }
    public function setYear(?int $year): void { $this->year = null !== $year && $year >= 1900 && $year <= 2100 ? $year : null; }
    public function getSerialNumber(): ?string { return $this->serialNumber; }
    public function setSerialNumber(?string $serial): void { $this->serialNumber = null !== $serial && '' !== trim($serial) ? trim($serial) : null; }
    public function getCreatedAt(): \DateTimeImmutable { return $this->createdAt; }

    public function getDisplayName(): string
    {
        return $this->label ?? ($this->name . (null !== $this->year ? ' (' . $this->year . ')' : ''));
    }
}
