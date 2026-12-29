<?php

declare(strict_types=1);

namespace App\Inventory;

use App\Entity\Product\ProductVariant;
use Sylius\Component\Inventory\Checker\AvailabilityCheckerInterface;
use Sylius\Component\Inventory\Model\StockableInterface;
use Symfony\Component\DependencyInjection\Attribute\AsDecorator;
use Symfony\Component\DependencyInjection\Attribute\AutowireDecorated;

/** Czesc mozna zamowic, gdy brakujaca ilosc jest u dostawcy (sprowadzimy ja do zamowienia). */
#[AsDecorator('sylius.checker.inventory.availability')]
final class SupplierAwareAvailabilityChecker implements AvailabilityCheckerInterface
{
    public function __construct(#[AutowireDecorated] private readonly AvailabilityCheckerInterface $inner)
    {
    }

    public function isStockAvailable(StockableInterface $stockable): bool
    {
        return $this->isStockSufficient($stockable, 1);
    }

    public function isStockSufficient(StockableInterface $stockable, int $quantity): bool
    {
        if ($this->inner->isStockSufficient($stockable, $quantity)) {
            return true;
        }

        if (!$stockable instanceof ProductVariant || null === $stockable->getSupplierOnHand()) {
            return false;
        }

        $own = max(0, $stockable->getOnHand() - $stockable->getOnHold());

        return $quantity <= $own + $stockable->getSupplierOnHand();
    }
}
