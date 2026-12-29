<?php

declare(strict_types=1);

namespace App\Entity\Catalog;

use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

/**
 * Pozycja na rysunku: numer odnosnika, miejsce na rysunku (w procentach) i czesc.
 * Czesc moze byc powiazana z produktem sklepu albo opisana tylko nazwa i numerem OEM.
 */
#[ORM\Entity]
#[ORM\Table(name: 'app_catalog_position')]
#[ORM\Index(name: 'app_catalog_position_product', columns: ['product_id'])]
class CatalogPosition
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: CatalogAssembly::class, inversedBy: 'positions')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private ?CatalogAssembly $assembly = null;

    /** Numer odnosnika na rysunku, np. "3" albo "12a". */
    #[ORM\Column(length: 10)]
    private string $number;

    /** Polozenie odnosnika w procentach szerokosci i wysokosci rysunku. */
    #[ORM\Column(type: 'float')]
    private float $x;

    #[ORM\Column(type: 'float')]
    private float $y;

    #[ORM\Column(length: 200)]
    private string $name;

    /** Nr rysunku (indeks producenta), np. "0133-030-510.20". */
    #[ORM\Column(length: 120, nullable: true)]
    private ?string $oemNumber = null;

    /** Inne numery tej czesci (stary numer, zamiennik), oddzielone przecinkami. */
    #[ORM\Column(name: 'additional_numbers', length: 255, nullable: true)]
    private ?string $additionalNumbers = null;

    /** Norma elementu znormalizowanego, np. "PN-M-85023". */
    #[ORM\Column(length: 120, nullable: true)]
    private ?string $standard = null;

    /**
     * Kolejne odnosniki tej samej pozycji na rysunku: [[x, y], ...] w procentach.
     *
     * @var list<array{0: float, 1: float}>|null
     */
    #[ORM\Column(name: 'extra_spots', type: 'json', nullable: true)]
    private ?array $extraSpots = null;

    #[ORM\Column]
    private int $quantity = 1;

    #[ORM\Column(length: 255, nullable: true)]
    private ?string $note = null;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: true, onDelete: 'SET NULL')]
    private ?Product $product = null;

    #[ORM\Column]
    private int $sortOrder = 0;

    public function __construct(string $number, float $x, float $y, string $name)
    {
        $this->number = $number;
        $this->x = $x;
        $this->y = $y;
        $this->name = $name;
    }

    public function getId(): ?int { return $this->id; }
    public function getAssembly(): ?CatalogAssembly { return $this->assembly; }
    public function setAssembly(?CatalogAssembly $assembly): void { $this->assembly = $assembly; }
    public function getNumber(): string { return $this->number; }
    public function setNumber(string $number): void { $this->number = $number; }
    public function getX(): float { return $this->x; }
    public function setX(float $x): void { $this->x = $x; }
    public function getY(): float { return $this->y; }
    public function setY(float $y): void { $this->y = $y; }
    public function getName(): string { return $this->name; }
    public function setName(string $name): void { $this->name = $name; }
    public function getOemNumber(): ?string { return $this->oemNumber; }
    public function setOemNumber(?string $oemNumber): void { $this->oemNumber = $oemNumber; }
    public function getAdditionalNumbers(): ?string { return $this->additionalNumbers; }
    public function setAdditionalNumbers(?string $additionalNumbers): void { $this->additionalNumbers = $additionalNumbers; }
    public function getStandard(): ?string { return $this->standard; }
    public function setStandard(?string $standard): void { $this->standard = $standard; }

    /** @return list<array{0: float, 1: float}> wszystkie odnosniki, z glownym na poczatku */
    public function getSpots(): array { return [[$this->x, $this->y], ...($this->extraSpots ?? [])]; }

    /** @return list<array{0: float, 1: float}> */
    public function getExtraSpots(): array { return $this->extraSpots ?? []; }

    /** @param list<array{0: float, 1: float}> $extraSpots */
    public function setExtraSpots(array $extraSpots): void { $this->extraSpots = [] === $extraSpots ? null : $extraSpots; }
    public function getQuantity(): int { return $this->quantity; }
    public function setQuantity(int $quantity): void { $this->quantity = $quantity; }
    public function getNote(): ?string { return $this->note; }
    public function setNote(?string $note): void { $this->note = $note; }
    public function getProduct(): ?Product { return $this->product; }
    public function setProduct(?Product $product): void { $this->product = $product; }
    public function getSortOrder(): int { return $this->sortOrder; }
    public function setSortOrder(int $sortOrder): void { $this->sortOrder = $sortOrder; }
}
