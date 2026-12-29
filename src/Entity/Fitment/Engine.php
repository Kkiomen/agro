<?php

declare(strict_types=1);

namespace App\Entity\Fitment;

use Doctrine\ORM\Mapping as ORM;

/** Silnik. Jeden silnik wystepuje w wielu maszynach, wiec czesc przypisuje sie do niego raz. */
#[ORM\Entity]
#[ORM\Table(name: 'app_engine')]
#[ORM\UniqueConstraint(name: 'app_engine_code', columns: ['code'])]
class Engine
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    /** Oznaczenie, np. "S-4003". */
    #[ORM\Column(length: 40)]
    private string $code;

    #[ORM\Column(length: 60)]
    private string $brand;

    #[ORM\Column(type: 'smallint')]
    private int $cylinders;

    /** Po czym klient pozna ten silnik bez dokumentow. */
    #[ORM\Column(length: 200, nullable: true)]
    private ?string $hint;

    public function __construct(string $code, string $brand, int $cylinders, ?string $hint = null)
    {
        $this->code = $code;
        $this->brand = $brand;
        $this->cylinders = $cylinders;
        $this->hint = $hint;
    }

    public function getId(): ?int { return $this->id; }
    public function getCode(): string { return $this->code; }
    public function getBrand(): string { return $this->brand; }
    public function getCylinders(): int { return $this->cylinders; }
    public function getHint(): ?string { return $this->hint; }
    public function getFullName(): string { return $this->brand . ' ' . $this->code; }

    public function getCylindersLabel(): string
    {
        return $this->cylinders . ' ' . ($this->cylinders >= 2 && $this->cylinders <= 4 ? 'cylindry' : 'cylindrów');
    }
}
