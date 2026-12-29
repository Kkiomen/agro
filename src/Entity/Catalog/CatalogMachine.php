<?php

declare(strict_types=1);

namespace App\Entity\Catalog;

use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

/** Maszyna lub ciagnik, dla ktorego jest katalog czesci (np. MTZ-80/82). */
#[ORM\Entity]
#[ORM\Table(name: 'app_catalog_machine')]
#[ORM\UniqueConstraint(name: 'app_catalog_machine_slug', columns: ['slug'])]
class CatalogMachine
{
    public const TYPE_TRACTOR = 'tractor';
    public const TYPE_MACHINE = 'machine';

    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 120)]
    private string $name;

    #[ORM\Column(length: 120)]
    private string $slug;

    #[ORM\Column(length: 60)]
    private string $brand;

    #[ORM\Column(length: 20)]
    private string $type = self::TYPE_TRACTOR;

    /** Krotki skrot na kafelku, np. "MTZ". */
    #[ORM\Column(length: 12)]
    private string $badge;

    #[ORM\Column(length: 255, nullable: true)]
    private ?string $subtitle = null;

    #[ORM\Column(type: 'text', nullable: true)]
    private ?string $description = null;

    #[ORM\Column]
    private int $position = 0;

    #[ORM\Column]
    private bool $enabled = true;

    /** @var Collection<int, CatalogAssembly> */
    #[ORM\OneToMany(targetEntity: CatalogAssembly::class, mappedBy: 'machine', cascade: ['persist', 'remove'], orphanRemoval: true)]
    #[ORM\OrderBy(['position' => 'ASC'])]
    private Collection $assemblies;

    public function __construct(string $name, string $slug, string $brand, string $badge, string $type = self::TYPE_TRACTOR)
    {
        $this->name = $name;
        $this->slug = $slug;
        $this->brand = $brand;
        $this->badge = $badge;
        $this->type = $type;
        $this->assemblies = new ArrayCollection();
    }

    public function getId(): ?int { return $this->id; }
    public function getName(): string { return $this->name; }
    public function setName(string $name): void { $this->name = $name; }
    public function getSlug(): string { return $this->slug; }
    public function setSlug(string $slug): void { $this->slug = $slug; }
    public function getBrand(): string { return $this->brand; }

    /** Marka + model bez powtorzen ("Ursus C-360", nie "Ursus Ursus C-360"). */
    public function getFullName(): string
    {
        return str_contains(mb_strtolower($this->name), mb_strtolower($this->brand)) ? $this->name : trim($this->brand . ' ' . $this->name);
    }
    public function setBrand(string $brand): void { $this->brand = $brand; }
    public function getType(): string { return $this->type; }
    public function setType(string $type): void { $this->type = $type; }
    public function isTractor(): bool { return self::TYPE_TRACTOR === $this->type; }
    public function getBadge(): string { return $this->badge; }
    public function setBadge(string $badge): void { $this->badge = $badge; }
    public function getSubtitle(): ?string { return $this->subtitle; }
    public function setSubtitle(?string $subtitle): void { $this->subtitle = $subtitle; }
    public function getDescription(): ?string { return $this->description; }
    public function setDescription(?string $description): void { $this->description = $description; }
    public function getPosition(): int { return $this->position; }
    public function setPosition(int $position): void { $this->position = $position; }
    public function isEnabled(): bool { return $this->enabled; }
    public function setEnabled(bool $enabled): void { $this->enabled = $enabled; }

    /** @return Collection<int, CatalogAssembly> */
    public function getAssemblies(): Collection { return $this->assemblies; }

    /** @return list<CatalogAssembly> */
    public function getEnabledAssemblies(): array
    {
        return array_values($this->assemblies->filter(static fn (CatalogAssembly $a): bool => $a->isEnabled())->toArray());
    }

    public function addAssembly(CatalogAssembly $assembly): void
    {
        if (!$this->assemblies->contains($assembly)) {
            $this->assemblies->add($assembly);
            $assembly->setMachine($this);
        }
    }

    public function getPartsCount(): int
    {
        $count = 0;
        foreach ($this->getEnabledAssemblies() as $assembly) {
            $count += $assembly->getPositions()->count();
        }

        return $count;
    }
}
