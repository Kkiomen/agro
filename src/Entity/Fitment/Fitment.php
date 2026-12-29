<?php

declare(strict_types=1);

namespace App\Entity\Fitment;

use App\Entity\Product\Product;
use App\Fitment\PartPlace;
use Doctrine\ORM\Mapping as ORM;

/**
 * Jedno powiazanie czesci: z konkretna maszyna, z silnikiem (czyli ze wszystkimi maszynami z tym silnikiem)
 * albo - gdy oba pola sa puste - czesc uniwersalna.
 * Klient widzi "Pasuje" tylko dla powiazan potwierdzonych przez specjaliste.
 */
#[ORM\Entity]
#[ORM\Table(name: 'app_fitment')]
#[ORM\Index(name: 'app_fitment_status', columns: ['status'])]
class Fitment
{
    public const STATUS_PROPOSED = 'proposed';
    public const STATUS_CONFIRMED = 'confirmed';
    /** Specjalista sprawdzil i czesc NIE pasuje. */
    public const STATUS_REJECTED = 'rejected';

    public const STATUSES = [
        self::STATUS_PROPOSED => 'Do sprawdzenia',
        self::STATUS_CONFIRMED => 'Pasuje',
        self::STATUS_REJECTED => 'Nie pasuje',
    ];

    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Product $product;

    #[ORM\ManyToOne(targetEntity: MachineVariant::class)]
    #[ORM\JoinColumn(name: 'variant_id', nullable: true, onDelete: 'CASCADE')]
    private ?MachineVariant $variant;

    #[ORM\ManyToOne(targetEntity: Engine::class)]
    #[ORM\JoinColumn(name: 'engine_id', nullable: true, onDelete: 'CASCADE')]
    private ?Engine $engine;

    #[ORM\Column(length: 40, enumType: PartPlace::class)]
    private PartPlace $place;

    #[ORM\Column(name: 'year_from', type: 'smallint', nullable: true)]
    private ?int $yearFrom = null;

    #[ORM\Column(name: 'year_to', type: 'smallint', nullable: true)]
    private ?int $yearTo = null;

    /** Uwaga dla klienta, np. "Kolo na jeden pasek". */
    #[ORM\Column(length: 255, nullable: true)]
    private ?string $note = null;

    #[ORM\Column(length: 20)]
    private string $status = self::STATUS_PROPOSED;

    /** Skad pochodzi propozycja, np. "Plik dostawcy". */
    #[ORM\Column(length: 80, nullable: true)]
    private ?string $source = null;

    #[ORM\Column(name: 'decided_by', length: 120, nullable: true)]
    private ?string $decidedBy = null;

    #[ORM\Column(name: 'decided_at', type: 'datetime_immutable', nullable: true)]
    private ?\DateTimeImmutable $decidedAt = null;

    public function __construct(Product $product, ?MachineVariant $variant, ?Engine $engine, PartPlace $place)
    {
        if (null !== $variant && null !== $engine) {
            throw new \InvalidArgumentException('Powiązanie dotyczy maszyny albo silnika, nie obu naraz.');
        }
        $this->product = $product;
        $this->variant = $variant;
        $this->engine = $engine;
        $this->place = $place;
    }

    public function getId(): ?int { return $this->id; }
    public function getProduct(): Product { return $this->product; }
    public function getVariant(): ?MachineVariant { return $this->variant; }
    public function getEngine(): ?Engine { return $this->engine; }
    public function getPlace(): PartPlace { return $this->place; }
    public function getYearFrom(): ?int { return $this->yearFrom; }
    public function getYearTo(): ?int { return $this->yearTo; }
    public function setYears(?int $from, ?int $to): void { $this->yearFrom = $from; $this->yearTo = $to; }
    public function getNote(): ?string { return $this->note; }
    public function setNote(?string $note): void { $this->note = null !== $note && '' !== trim($note) ? mb_substr(trim($note), 0, 255) : null; }
    public function getStatus(): string { return $this->status; }
    public function getStatusLabel(): string { return self::STATUSES[$this->status]; }
    public function getSource(): ?string { return $this->source; }
    public function setSource(?string $source): void { $this->source = $source; }
    public function getDecidedBy(): ?string { return $this->decidedBy; }
    public function getDecidedAt(): ?\DateTimeImmutable { return $this->decidedAt; }
    public function isUniversal(): bool { return null === $this->variant && null === $this->engine; }
    public function hasYearLimit(): bool { return null !== $this->yearFrom || null !== $this->yearTo; }

    public function decide(string $status, string $by, ?\DateTimeImmutable $at = null): void
    {
        if (!isset(self::STATUSES[$status])) {
            throw new \InvalidArgumentException(sprintf('Nieznany status „%s”.', $status));
        }
        $this->status = $status;
        $proposed = self::STATUS_PROPOSED === $status;
        $this->decidedBy = $proposed ? null : mb_substr($by, 0, 120);
        $this->decidedAt = $proposed ? null : ($at ?? new \DateTimeImmutable());
    }

    public function covers(MachineVariant $variant): bool
    {
        if ($this->isUniversal()) {
            return true;
        }

        return null !== $this->variant
            ? $this->variant === $variant
            : null !== $variant->getEngine() && $this->engine === $variant->getEngine();
    }

    public function coversYear(int $year): bool
    {
        return (null === $this->yearFrom || $year >= $this->yearFrom) && (null === $this->yearTo || $year <= $this->yearTo);
    }

    public function getYearsLabel(): string
    {
        return match (true) {
            null !== $this->yearFrom && null !== $this->yearTo => 'roczniki ' . $this->yearFrom . '–' . $this->yearTo,
            null !== $this->yearFrom => 'roczniki od ' . $this->yearFrom,
            null !== $this->yearTo => 'roczniki do ' . $this->yearTo,
            default => 'wszystkie roczniki',
        };
    }

    public function getTargetLabel(): string
    {
        return match (true) {
            null !== $this->variant => $this->variant->getFullName(),
            null !== $this->engine => 'Każda maszyna z silnikiem ' . $this->engine->getFullName(),
            default => 'Część uniwersalna',
        };
    }
}
