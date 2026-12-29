<?php

declare(strict_types=1);

namespace App\Entity\Product;

use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;
use Sylius\Component\Core\Model\Product as BaseProduct;
use Sylius\Component\Product\Model\ProductTranslationInterface;
use Sylius\MolliePlugin\Entity\ProductInterface;
use Sylius\MolliePlugin\Entity\ProductTrait;

#[ORM\Entity]
#[ORM\Table(name: 'sylius_product')]
#[ORM\Index(name: 'app_product_interchange_group', columns: ['interchange_group'])]
class Product extends BaseProduct implements ProductInterface
{
    use ProductTrait;

    public const QUALITY_ORIGINAL = 'original';
    public const QUALITY_PREMIUM = 'premium';
    public const QUALITY_ECONOMY = 'economy';
    public const QUALITY_REGENERATED = 'regenerated';

    public const QUALITIES = [
        self::QUALITY_ORIGINAL => 'Oryginał',
        self::QUALITY_PREMIUM => 'Zamiennik premium',
        self::QUALITY_ECONOMY => 'Zamiennik ekonomiczny',
        self::QUALITY_REGENERATED => 'Regenerowana',
    ];

    /** Jakosc czesci: oryginal, zamiennik premium/ekonomiczny, regenerowana. */
    #[ORM\Column(name: 'part_quality', length: 20, nullable: true)]
    private ?string $partQuality = null;

    /** Produkty z ta sama grupa sa wzajemnymi zamiennikami (np. "pompa-wody-mtz"). */
    #[ORM\Column(name: 'interchange_group', length: 64, nullable: true)]
    private ?string $interchangeGroup = null;

    /** Kaucja za zuzyta czesc (w groszach, brutto) - zwracana po oddaniu starej sztuki. */
    #[ORM\Column(name: 'core_deposit', nullable: true)]
    private ?int $coreDeposit = null;

    /** Wymiary w mm: srednica wewnetrzna d, zewnetrzna D, szerokosc/wysokosc B, dlugosc L. */
    #[ORM\Column(name: 'dim_inner', type: 'float', nullable: true)]
    private ?float $dimInner = null;

    #[ORM\Column(name: 'dim_outer', type: 'float', nullable: true)]
    private ?float $dimOuter = null;

    #[ORM\Column(name: 'dim_width', type: 'float', nullable: true)]
    private ?float $dimWidth = null;

    #[ORM\Column(name: 'dim_length', type: 'float', nullable: true)]
    private ?float $dimLength = null;

    /** @var Collection<int, PartNumber> */
    #[ORM\OneToMany(targetEntity: PartNumber::class, mappedBy: 'product', cascade: ['persist'], orphanRemoval: true)]
    #[ORM\OrderBy(['type' => 'ASC', 'number' => 'ASC'])]
    private Collection $partNumbers;

    public function __construct()
    {
        parent::__construct();
        $this->partNumbers = new ArrayCollection();
    }

    protected function createTranslation(): ProductTranslationInterface
    {
        return new ProductTranslation();
    }

    public function getPartQuality(): ?string { return $this->partQuality; }
    public function setPartQuality(?string $partQuality): void
    {
        $this->partQuality = null !== $partQuality && isset(self::QUALITIES[$partQuality]) ? $partQuality : null;
    }
    public function getPartQualityLabel(): ?string { return null !== $this->partQuality ? self::QUALITIES[$this->partQuality] : null; }

    public function getInterchangeGroup(): ?string { return $this->interchangeGroup; }
    public function setInterchangeGroup(?string $group): void
    {
        $group = null !== $group ? trim(mb_strtolower($group)) : null;
        $this->interchangeGroup = '' === $group ? null : $group;
    }

    public function getCoreDeposit(): ?int { return $this->coreDeposit; }
    public function setCoreDeposit(?int $coreDeposit): void { $this->coreDeposit = null !== $coreDeposit && $coreDeposit > 0 ? $coreDeposit : null; }

    public function getDimInner(): ?float { return $this->dimInner; }
    public function setDimInner(?float $v): void { $this->dimInner = $v ?: null; }
    public function getDimOuter(): ?float { return $this->dimOuter; }
    public function setDimOuter(?float $v): void { $this->dimOuter = $v ?: null; }
    public function getDimWidth(): ?float { return $this->dimWidth; }
    public function setDimWidth(?float $v): void { $this->dimWidth = $v ?: null; }
    public function getDimLength(): ?float { return $this->dimLength; }
    public function setDimLength(?float $v): void { $this->dimLength = $v ?: null; }

    public function hasDimensions(): bool
    {
        return null !== $this->dimInner || null !== $this->dimOuter || null !== $this->dimWidth || null !== $this->dimLength;
    }

    /** @return Collection<int, PartNumber> */
    public function getPartNumbers(): Collection { return $this->partNumbers; }

    public function addPartNumber(PartNumber $partNumber): void
    {
        if (!$this->partNumbers->contains($partNumber)) {
            $partNumber->setProduct($this);
            $this->partNumbers->add($partNumber);
        }
    }

    public function removePartNumber(PartNumber $partNumber): void
    {
        $this->partNumbers->removeElement($partNumber);
    }

    /**
     * Numery w formie tekstu do edycji w adminie: jeden na linie, "numer | typ | marka".
     * Typ: oem, zamiennik, stary, producent (domyslnie oem).
     */
    public function getPartNumbersText(): string
    {
        return implode("\n", array_map(static fn (PartNumber $n): string => rtrim(sprintf('%s | %s | %s', $n->getNumber(), $n->getTypeKeyword(), $n->getBrand() ?? ''), ' |'), $this->partNumbers->toArray()));
    }

    public function setPartNumbersText(?string $text): void
    {
        $wanted = [];
        foreach (preg_split('/\R/', (string) $text) ?: [] as $line) {
            $parsed = PartNumber::parseLine($line);
            if (null !== $parsed) {
                $wanted[$parsed['type'] . '|' . PartNumber::normalize($parsed['number'])] = $parsed;
            }
        }

        foreach ($this->partNumbers->toArray() as $existing) {
            $key = $existing->getType() . '|' . $existing->getNormalized();
            if (isset($wanted[$key])) {
                $existing->setNumber($wanted[$key]['number']);
                $existing->setBrand($wanted[$key]['brand']);
                unset($wanted[$key]);
                continue;
            }
            $this->removePartNumber($existing);
        }

        foreach ($wanted as $parsed) {
            $this->addPartNumber(new PartNumber($parsed['number'], $parsed['type'], $parsed['brand']));
        }
    }
}
