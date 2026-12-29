<?php

declare(strict_types=1);

namespace App\OrderProcessing;

use App\Entity\Shop\ServiceKit;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Core\Model\AdjustmentInterface;
use Sylius\Component\Core\Model\OrderInterface;
use Sylius\Component\Order\Factory\AdjustmentFactoryInterface;
use Sylius\Component\Order\Model\OrderInterface as BaseOrderInterface;
use Sylius\Component\Order\Processor\OrderProcessorInterface;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\DependencyInjection\Attribute\AutoconfigureTag;

/**
 * Rabat za zestaw serwisowy: gdy w koszyku sa wszystkie czesci zestawu (w wymaganych ilosciach),
 * kazda sztuka nalezaca do kompletu dostaje rabat procentowy jako promocja (liczona przed VAT, widoczna w koszyku).
 */
#[AutoconfigureTag('sylius.order_processor', ['priority' => 15])]
final class ServiceKitDiscountProcessor implements OrderProcessorInterface
{
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire(service: 'sylius.factory.adjustment')]
        private readonly AdjustmentFactoryInterface $adjustmentFactory,
    ) {
    }

    public function process(BaseOrderInterface $order): void
    {
        if (!$order instanceof OrderInterface || !$order->canBeProcessed() || $order->getItems()->isEmpty()) {
            return;
        }

        $quantities = [];
        $items = [];
        foreach ($order->getItems() as $item) {
            $productId = $item->getProduct()?->getId();
            if (null !== $productId) {
                $quantities[$productId] = ($quantities[$productId] ?? 0) + $item->getQuantity();
                $items[$productId][] = $item;
            }
        }

        /** @var list<ServiceKit> $kits */
        $kits = $this->entityManager->getRepository(ServiceKit::class)->findBy(['enabled' => true]);
        foreach ($kits as $kit) {
            if ($kit->getDiscountPercent() <= 0 || $kit->getItems()->isEmpty()) {
                continue;
            }

            $sets = PHP_INT_MAX;
            foreach ($kit->getItems() as $kitItem) {
                $sets = min($sets, intdiv($quantities[$kitItem->getProduct()->getId()] ?? 0, $kitItem->getQuantity()));
            }
            if ($sets < 1) {
                continue;
            }

            $rate = $kit->getDiscountPercent() / 100;
            foreach ($kit->getItems() as $kitItem) {
                $productId = $kitItem->getProduct()->getId();
                $remaining = $kitItem->getQuantity() * $sets;
                $quantities[$productId] -= $remaining; // te sztuki nie licza sie juz do kolejnych zestawow
                foreach ($items[$productId] as $orderItem) {
                    foreach ($orderItem->getUnits() as $unit) {
                        if ($remaining <= 0) {
                            break 2;
                        }
                        $amount = (int) round($orderItem->getUnitPrice() * $rate);
                        if ($amount <= 0) {
                            continue;
                        }
                        $adjustment = $this->adjustmentFactory->createWithData(
                            AdjustmentInterface::ORDER_PROMOTION_ADJUSTMENT,
                            'Rabat za zestaw: ' . $kit->getName(),
                            -min($amount, $unit->getTotal()),
                            false,
                            ['kit' => $kit->getSlug()],
                        );
                        $adjustment->setOriginCode('kit_' . mb_substr($kit->getSlug(), 0, 40));
                        $unit->addAdjustment($adjustment);
                        --$remaining;
                    }
                }
            }
        }
    }
}
