<?php

declare(strict_types=1);

namespace App\Entity\Fitment;

use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

/**
 * Czesc podobna wskazana przez specjaliste, z wyjasnieniem roznicy.
 * To nie jest zamiennik: zamienniki (grupa zamiennosci) mozna kupic w ciemno, podobna wymaga sprawdzenia roznicy.
 */
#[ORM\Entity]
#[ORM\Table(name: 'app_similar_part')]
#[ORM\UniqueConstraint(name: 'app_similar_part_pair', columns: ['product_id', 'similar_id'])]
class SimilarPart
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Product $product;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(name: 'similar_id', nullable: false, onDelete: 'CASCADE')]
    private Product $similar;

    /** Czym sie rozni, np. "O 2 mm wezszy". */
    #[ORM\Column(length: 255)]
    private string $difference;

    #[ORM\Column(name: 'added_by', length: 120)]
    private string $addedBy;

    public function __construct(Product $product, Product $similar, string $difference, string $addedBy)
    {
        if ($product === $similar) {
            throw new \InvalidArgumentException('Część nie może być podobna do samej siebie.');
        }
        $this->product = $product;
        $this->similar = $similar;
        $this->difference = mb_substr(trim($difference), 0, 255);
        $this->addedBy = mb_substr($addedBy, 0, 120);
    }

    public function getId(): ?int { return $this->id; }
    public function getProduct(): Product { return $this->product; }
    public function getSimilar(): Product { return $this->similar; }
    public function getDifference(): string { return $this->difference; }
    public function getAddedBy(): string { return $this->addedBy; }
}
