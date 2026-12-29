<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Catalog\CatalogMachine;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

/**
 * Zestaw serwisowy, np. "Przeglad MTZ-82 co 500 mth": lista czesci dodawana do koszyka jednym klikiem.
 * Gdy w koszyku sa wszystkie czesci zestawu, naliczany jest rabat zestawu.
 */
#[ORM\Entity]
#[ORM\Table(name: 'app_service_kit')]
class ServiceKit
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 160)]
    private string $name;

    #[ORM\Column(length: 160, unique: true)]
    private string $slug;

    #[ORM\Column(type: 'text', nullable: true)]
    private ?string $description = null;

    /** Np. "co 500 mth" albo "przed sezonem". */
    #[ORM\Column(name: "service_interval", length: 80, nullable: true)]
    private ?string $interval = null;

    #[ORM\ManyToOne(targetEntity: CatalogMachine::class)]
    #[ORM\JoinColumn(nullable: true, onDelete: 'SET NULL')]
    private ?CatalogMachine $machine = null;

    #[ORM\Column(name: 'discount_percent', type: 'decimal', precision: 5, scale: 2, options: ['default' => '0.00'])]
    private string $discountPercent = '0';

    #[ORM\Column(options: ['default' => true])]
    private bool $enabled = true;

    #[ORM\Column(options: ['default' => 0])]
    private int $position = 0;

    /** @var Collection<int, ServiceKitItem> */
    #[ORM\OneToMany(targetEntity: ServiceKitItem::class, mappedBy: 'kit', cascade: ['persist'], orphanRemoval: true)]
    #[ORM\OrderBy(['position' => 'ASC'])]
    private Collection $items;

    public function __construct(string $name, string $slug)
    {
        $this->name = $name;
        $this->slug = $slug;
        $this->items = new ArrayCollection();
    }

    public function getId(): ?int { return $this->id; }
    public function getName(): string { return $this->name; }
    public function setName(string $name): void { $this->name = $name; }
    public function getSlug(): string { return $this->slug; }
    public function setSlug(string $slug): void { $this->slug = $slug; }
    public function getDescription(): ?string { return $this->description; }
    public function setDescription(?string $d): void { $this->description = $d ?: null; }
    public function getInterval(): ?string { return $this->interval; }
    public function setInterval(?string $i): void { $this->interval = $i ?: null; }
    public function getMachine(): ?CatalogMachine { return $this->machine; }
    public function setMachine(?CatalogMachine $m): void { $this->machine = $m; }
    public function getDiscountPercent(): float { return (float) $this->discountPercent; }
    public function setDiscountPercent(float $p): void { $this->discountPercent = (string) round(max(0.0, min(50.0, $p)), 2); }
    public function isEnabled(): bool { return $this->enabled; }
    public function setEnabled(bool $e): void { $this->enabled = $e; }
    public function getPosition(): int { return $this->position; }
    public function setPosition(int $p): void { $this->position = $p; }
    /** @return Collection<int, ServiceKitItem> */
    public function getItems(): Collection { return $this->items; }

    public function addItem(ServiceKitItem $item): void
    {
        $item->setKit($this);
        $item->setPosition($this->items->count());
        $this->items->add($item);
    }

    public function removeItem(ServiceKitItem $item): void { $this->items->removeElement($item); }
}
