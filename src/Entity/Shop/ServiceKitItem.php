<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'app_service_kit_item')]
class ServiceKitItem
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: ServiceKit::class, inversedBy: 'items')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private ?ServiceKit $kit = null;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Product $product;

    #[ORM\Column]
    private int $quantity;

    #[ORM\Column(options: ['default' => 0])]
    private int $position = 0;

    public function __construct(Product $product, int $quantity = 1)
    {
        $this->product = $product;
        $this->quantity = max(1, $quantity);
    }

    public function getId(): ?int { return $this->id; }
    public function getKit(): ?ServiceKit { return $this->kit; }
    public function setKit(?ServiceKit $kit): void { $this->kit = $kit; }
    public function getProduct(): Product { return $this->product; }
    public function getQuantity(): int { return $this->quantity; }
    public function setQuantity(int $q): void { $this->quantity = max(1, $q); }
    public function getPosition(): int { return $this->position; }
    public function setPosition(int $p): void { $this->position = $p; }
}
