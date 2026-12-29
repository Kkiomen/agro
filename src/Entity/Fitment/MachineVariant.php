<?php

declare(strict_types=1);

namespace App\Entity\Fitment;

use App\Entity\Catalog\CatalogMachine;
use Doctrine\ORM\Mapping as ORM;

/**
 * Konkretna maszyna do doboru czesci: marka + model + silnik.
 * Dwa warianty o tym samym modelu (C-360 z S-4003 i z Perkinsem) powoduja pytanie o silnik.
 */
#[ORM\Entity]
#[ORM\Table(name: 'app_machine_variant')]
#[ORM\UniqueConstraint(name: 'app_machine_variant_slug', columns: ['slug'])]
class MachineVariant
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 60)]
    private string $brand;

    /** Model, o ktory pytamy klienta (np. "C-360"). */
    #[ORM\Column(length: 80)]
    private string $model;

    /** Pelna nazwa wariantu bez marki (np. "C-360-3P"). */
    #[ORM\Column(length: 100)]
    private string $name;

    #[ORM\Column(length: 120)]
    private string $slug;

    #[ORM\ManyToOne(targetEntity: Engine::class)]
    #[ORM\JoinColumn(name: 'engine_id', nullable: true, onDelete: 'SET NULL')]
    private ?Engine $engine;

    #[ORM\ManyToOne(targetEntity: CatalogMachine::class)]
    #[ORM\JoinColumn(name: 'catalog_machine_id', nullable: true, onDelete: 'SET NULL')]
    private ?CatalogMachine $catalogMachine = null;

    #[ORM\Column(name: 'year_from', type: 'smallint', nullable: true)]
    private ?int $yearFrom = null;

    #[ORM\Column(name: 'year_to', type: 'smallint', nullable: true)]
    private ?int $yearTo = null;

    /** Inne zapisy nazwy po przecinku, uzywane przez wyszukiwarke ("C360, C 360"). */
    #[ORM\Column(length: 255)]
    private string $aliases = '';

    /** Kolor na ilustracji maszyny. */
    #[ORM\Column(length: 20)]
    private string $color = 'red';

    #[ORM\Column]
    private int $position = 0;

    public function __construct(string $brand, string $model, string $name, string $slug, ?Engine $engine)
    {
        $this->brand = $brand;
        $this->model = $model;
        $this->name = $name;
        $this->slug = $slug;
        $this->engine = $engine;
    }

    public function getId(): ?int { return $this->id; }
    public function getBrand(): string { return $this->brand; }
    public function getModel(): string { return $this->model; }
    public function getName(): string { return $this->name; }
    public function getSlug(): string { return $this->slug; }
    public function getEngine(): ?Engine { return $this->engine; }
    public function getCatalogMachine(): ?CatalogMachine { return $this->catalogMachine; }
    public function setCatalogMachine(?CatalogMachine $machine): void { $this->catalogMachine = $machine; }
    public function getYearFrom(): ?int { return $this->yearFrom; }
    public function getYearTo(): ?int { return $this->yearTo; }
    public function setYears(?int $from, ?int $to): void { $this->yearFrom = $from; $this->yearTo = $to; }
    public function setAliases(string $aliases): void { $this->aliases = $aliases; }
    public function getColor(): string { return $this->color; }
    public function setColor(string $color): void { $this->color = $color; }
    public function getPosition(): int { return $this->position; }
    public function setPosition(int $position): void { $this->position = $position; }
    public function getFullName(): string { return $this->brand . ' ' . $this->name; }

    /** @return list<string> */
    public function getAliasList(): array
    {
        return array_values(array_filter(array_map('trim', explode(',', $this->aliases)), static fn (string $a): bool => '' !== $a));
    }

    public function getYearsLabel(): ?string
    {
        return match (true) {
            null !== $this->yearFrom && null !== $this->yearTo => $this->yearFrom . '–' . $this->yearTo,
            null !== $this->yearFrom => 'od ' . $this->yearFrom,
            null !== $this->yearTo => 'do ' . $this->yearTo,
            default => null,
        };
    }
}
