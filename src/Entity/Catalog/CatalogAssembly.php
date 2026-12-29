<?php

declare(strict_types=1);

namespace App\Entity\Catalog;

use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

/** Zespol maszyny z rysunkiem rozstrzelonym (np. "Pompa wodna"). */
#[ORM\Entity]
#[ORM\Table(name: 'app_catalog_assembly')]
#[ORM\UniqueConstraint(name: 'app_catalog_assembly_slug', columns: ['machine_id', 'slug'])]
class CatalogAssembly
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: CatalogMachine::class, inversedBy: 'assemblies')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private ?CatalogMachine $machine = null;

    #[ORM\Column(length: 160)]
    private string $name;

    #[ORM\Column(length: 160)]
    private string $slug;

    /** Numer grupy z katalogu producenta, np. "13". */
    #[ORM\Column(length: 30, nullable: true)]
    private ?string $groupNumber = null;

    /** Nr rysunku calego zespolu, np. "0133-030-500.20". */
    #[ORM\Column(name: 'drawing_number', length: 60, nullable: true)]
    private ?string $drawingNumber = null;

    /** Sciezka rysunku wzgledem katalogu public/, np. "media/catalog/pompa-wodna.svg". */
    #[ORM\Column(length: 255)]
    private string $diagram;

    #[ORM\Column(type: 'text', nullable: true)]
    private ?string $note = null;

    /** Produkt "zespol kompletny" (np. cala pompa), jesli sklep go sprzedaje. */
    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(name: 'complete_product_id', nullable: true, onDelete: 'SET NULL')]
    private ?Product $completeProduct = null;

    #[ORM\Column]
    private int $position = 0;

    #[ORM\Column]
    private bool $enabled = true;

    /** @var Collection<int, CatalogPosition> */
    #[ORM\OneToMany(targetEntity: CatalogPosition::class, mappedBy: 'assembly', cascade: ['persist', 'remove'], orphanRemoval: true)]
    #[ORM\OrderBy(['sortOrder' => 'ASC'])]
    private Collection $positions;

    public function __construct(string $name, string $slug, string $diagram)
    {
        $this->name = $name;
        $this->slug = $slug;
        $this->diagram = $diagram;
        $this->positions = new ArrayCollection();
    }

    public function getId(): ?int { return $this->id; }
    public function getMachine(): ?CatalogMachine { return $this->machine; }
    public function setMachine(?CatalogMachine $machine): void { $this->machine = $machine; }
    public function getName(): string { return $this->name; }
    public function setName(string $name): void { $this->name = $name; }
    public function getSlug(): string { return $this->slug; }
    public function setSlug(string $slug): void { $this->slug = $slug; }
    public function getGroupNumber(): ?string { return $this->groupNumber; }
    public function setGroupNumber(?string $groupNumber): void { $this->groupNumber = $groupNumber; }
    public function getDrawingNumber(): ?string { return $this->drawingNumber; }
    public function setDrawingNumber(?string $drawingNumber): void { $this->drawingNumber = $drawingNumber; }
    public function getDiagram(): string { return $this->diagram; }
    public function setDiagram(string $diagram): void { $this->diagram = $diagram; }
    public function getNote(): ?string { return $this->note; }
    public function setNote(?string $note): void { $this->note = $note; }
    public function getCompleteProduct(): ?Product { return $this->completeProduct; }
    public function setCompleteProduct(?Product $product): void { $this->completeProduct = $product; }
    public function getPosition(): int { return $this->position; }
    public function setPosition(int $position): void { $this->position = $position; }
    public function isEnabled(): bool { return $this->enabled; }
    public function setEnabled(bool $enabled): void { $this->enabled = $enabled; }

    /** @return Collection<int, CatalogPosition> */
    public function getPositions(): Collection { return $this->positions; }

    public function addPosition(CatalogPosition $position): void
    {
        if (!$this->positions->contains($position)) {
            $position->setSortOrder($this->positions->count());
            $this->positions->add($position);
            $position->setAssembly($this);
        }
    }

    public function getLinkedPartsCount(): int
    {
        return $this->positions->filter(static fn (CatalogPosition $p): bool => null !== $p->getProduct())->count();
    }
}
