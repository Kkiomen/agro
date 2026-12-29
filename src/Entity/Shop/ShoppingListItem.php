<?php

declare(strict_types=1);

namespace App\Entity\Shop;

use App\Entity\Product\Product;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'app_shopping_list_item')]
class ShoppingListItem
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(targetEntity: ShoppingList::class, inversedBy: 'items')]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private ShoppingList $list;

    #[ORM\ManyToOne(targetEntity: Product::class)]
    #[ORM\JoinColumn(nullable: false, onDelete: 'CASCADE')]
    private Product $product;

    #[ORM\Column]
    private int $quantity;

    public function __construct(ShoppingList $list, Product $product, int $quantity)
    {
        $this->list = $list;
        $this->product = $product;
        $this->setQuantity($quantity);
    }

    public function getId(): ?int { return $this->id; }
    public function getList(): ShoppingList { return $this->list; }
    public function getProduct(): Product { return $this->product; }
    public function getQuantity(): int { return $this->quantity; }
    public function setQuantity(int $quantity): void { $this->quantity = max(1, min(9999, $quantity)); }
}
