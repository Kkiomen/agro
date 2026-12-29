<?php

declare(strict_types=1);

namespace App\OrderProcessing;

use App\Entity\Product\Product;
use Sylius\Component\Core\Model\OrderInterface;
use Sylius\Component\Order\Factory\AdjustmentFactoryInterface;
use Sylius\Component\Order\Model\OrderInterface as BaseOrderInterface;
use Sylius\Component\Order\Processor\OrderProcessorInterface;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\DependencyInjection\Attribute\AutoconfigureTag;

/**
 * Kaucja za zuzyta czesc (np. regenerowany rozrusznik): doliczana do zamowienia jako osobna pozycja,
 * zwracana klientowi po odeslaniu starej sztuki. Nie jest objeta rabatami ani VAT.
 */
#[AutoconfigureTag('sylius.order_processor', ['priority' => 5])]
final class CoreDepositProcessor implements OrderProcessorInterface
{
    public const ADJUSTMENT_TYPE = 'agrosello_core_deposit';

    public function __construct(
        #[Autowire(service: 'sylius.factory.adjustment')]
        private readonly AdjustmentFactoryInterface $adjustmentFactory,
    ) {
    }

    public function process(BaseOrderInterface $order): void
    {
        if (!$order instanceof OrderInterface || !$order->canBeProcessed()) {
            return;
        }

        $order->removeAdjustmentsRecursively(self::ADJUSTMENT_TYPE);

        foreach ($order->getItems() as $item) {
            $product = $item->getProduct();
            if (!$product instanceof Product || null === $product->getCoreDeposit()) {
                continue;
            }
            $adjustment = $this->adjustmentFactory->createWithData(
                self::ADJUSTMENT_TYPE,
                sprintf('Kaucja zwrotna: %s × %d', $product->getName(), $item->getQuantity()),
                $product->getCoreDeposit() * $item->getQuantity(),
                false,
                ['product' => $product->getCode()],
            );
            $order->addAdjustment($adjustment);
        }
    }
}
