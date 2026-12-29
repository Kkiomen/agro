<?php

declare(strict_types=1);

namespace App\Inventory;

use App\Entity\Product\ProductVariant;
use Sylius\Component\Core\Inventory\Operator\OrderInventoryOperatorInterface;
use Sylius\Component\Core\Model\OrderInterface;
use Symfony\Component\DependencyInjection\Attribute\AsDecorator;
use Symfony\Component\DependencyInjection\Attribute\AutowireDecorated;

/**
 * Przy rezerwacji zamowienia brakujace sztuki "przechodza" ze stanu dostawcy na nasz stan
 * (zamawiamy je w hurtowni). Dzieki temu standardowe operacje Sylius (hold/sell) dzialaja bez zmian.
 */
#[AsDecorator('sylius.custom_operator.inventory.order_inventory')]
final class SupplierBackorderInventoryOperator implements OrderInventoryOperatorInterface
{
    public function __construct(#[AutowireDecorated] private readonly OrderInventoryOperatorInterface $inner)
    {
    }

    public function hold(OrderInterface $order): void
    {
        foreach ($order->getItems() as $item) {
            $variant = $item->getVariant();
            if (!$variant instanceof ProductVariant || !$variant->isTracked() || null === $variant->getSupplierOnHand()) {
                continue;
            }

            $own = max(0, $variant->getOnHand() - $variant->getOnHold());
            $shortfall = min($item->getQuantity() - $own, $variant->getSupplierOnHand());
            if ($shortfall > 0) {
                $variant->setOnHand($variant->getOnHand() + $shortfall);
                $variant->setSupplierOnHand($variant->getSupplierOnHand() - $shortfall);
            }
        }

        $this->inner->hold($order);
    }

    public function sell(OrderInterface $order): void
    {
        $this->inner->sell($order);
    }

    public function cancel(OrderInterface $order): void
    {
        $this->inner->cancel($order);
    }
}
