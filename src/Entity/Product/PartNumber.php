<?php

declare(strict_types=1);

namespace App\Entity\Product;

use Doctrine\ORM\Mapping as ORM;

/**
 * Dodatkowy numer czesci: numer oryginalu (OEM), numer zamiennika, stary numer lub numer producenta.
 * Pole "normalized" (bez spacji, kresek, kropek) sluzy do wyszukiwania niezaleznie od zapisu.
 */
#[ORM\Entity]
#[ORM\Table(name: 'app_part_number')]
#[ORM\Index(name: 'app_part_number_normalized', columns: ['normalized'])]
class PartNumber
{
    public const TYPE_OEM = 'oem';
    public const TYPE_REPLACEMENT = 'replacement';
    public const TYPE_OLD = 'old';
    public const TYPE_MANUFACTURER = 'manufacturer';

    public const LABELS = [
        self::TYPE_OEM => 'Nr oryginału (OEM)',
        self::TYPE_MANUFACTURER => 'Nr producenta',
        self::TYPE_REPLACEMENT => 'Nr zamiennika',
        self::TYPE_OLD => 'Stary numer',
    ];

    /** Slowa uzywane w polu tekstowym w adminie. */
    private const KEYWORDS = [
        'oem' => self::TYPE_OEM, 'oryginal' => self::TYPE_OEM, 'oryginał' => self::TYPE_OEM,
        'zamiennik' => self::TYPE_REPLACEMENT, 'replacement' => self::TYPE_REPLACEMENT,
        'stary' => self::TYPE_OLD, 'old' => self::TYPE_OLD,
        'producent' => self::TYPE_MANUFACTURER, 'manufacturer' => self::TYPE_MANUFACTURER,
    ];

    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Product::class, inversedBy: 'partNumbers')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private ?Product $product = null;

    #[ORM\Column(length: 64)]
    private string $number;

    #[ORM\Column(length: 64)]
    private string $normalized;

    #[ORM\Column(length: 20)]
    private string $type;

    #[ORM\Column(length: 80, nullable: true)]
    private ?string $brand;

    public function __construct(string $number, string $type = self::TYPE_OEM, ?string $brand = null)
    {
        $this->setNumber($number);
        $this->type = isset(self::LABELS[$type]) ? $type : self::TYPE_OEM;
        $this->setBrand($brand);
    }

    /** Usuwa spacje, kreski, kropki i ukosniki: "240-1307 010" -> "2401307010". */
    public static function normalize(string $number): string
    {
        return mb_strtoupper((string) preg_replace('/[\s\-\.\/_]+/u', '', $number));
    }

    /** @return array{number: string, type: string, brand: ?string}|null */
    public static function parseLine(string $line): ?array
    {
        $parts = array_map('trim', explode('|', $line));
        $number = $parts[0] ?? '';
        if ('' === $number || '' === self::normalize($number)) {
            return null;
        }
        $keyword = mb_strtolower($parts[1] ?? '');

        return [
            'number' => mb_substr($number, 0, 64),
            'type' => self::KEYWORDS[$keyword] ?? self::TYPE_OEM,
            'brand' => '' !== ($parts[2] ?? '') ? mb_substr($parts[2], 0, 80) : null,
        ];
    }

    public function getId(): ?int { return $this->id; }
    public function getProduct(): ?Product { return $this->product; }
    public function setProduct(?Product $product): void { $this->product = $product; }
    public function getNumber(): string { return $this->number; }
    public function setNumber(string $number): void
    {
        $this->number = mb_substr(trim($number), 0, 64);
        $this->normalized = mb_substr(self::normalize($number), 0, 64);
    }
    public function getNormalized(): string { return $this->normalized; }
    public function getType(): string { return $this->type; }
    public function getTypeLabel(): string { return self::LABELS[$this->type]; }
    public function getTypeKeyword(): string
    {
        return match ($this->type) {
            self::TYPE_REPLACEMENT => 'zamiennik',
            self::TYPE_OLD => 'stary',
            self::TYPE_MANUFACTURER => 'producent',
            default => 'oem',
        };
    }
    public function getBrand(): ?string { return $this->brand; }
    public function setBrand(?string $brand): void { $this->brand = null !== $brand && '' !== trim($brand) ? trim($brand) : null; }
}
