<?php

declare(strict_types=1);

namespace App\Pricing;

use Sylius\Component\Core\Calculator\ProductVariantPricesCalculatorInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Symfony\Component\DependencyInjection\Attribute\AsDecorator;
use Symfony\Component\DependencyInjection\Attribute\AutowireDecorated;

/**
 * Ceny dla grup klientow (np. "Warsztaty -8%", "Sklepy czesci -15%") w koszyku i zamowieniu.
 * Cena katalogowa (calculateOriginal) zostaje bez zmian. Wyswietlanie w katalogu: CustomerGroupCatalogPriceCalculator.
 */
#[AsDecorator('sylius.calculator.product_variant_price')]
final class CustomerGroupPriceCalculator implements ProductVariantPricesCalculatorInterface
{
    public function __construct(
        #[AutowireDecorated] private readonly ProductVariantPricesCalculatorInterface $inner,
        private readonly GroupDiscount $groupDiscount,
    ) {
    }

    public function calculate(ProductVariantInterface $productVariant, array $context): int
    {
        return $this->groupDiscount->apply($this->inner->calculate($productVariant, $context), $context);
    }

    public function calculateOriginal(ProductVariantInterface $productVariant, array $context): int
    {
        return $this->inner->calculateOriginal($productVariant, $context);
    }

    public function calculateLowestPriceBeforeDiscount(ProductVariantInterface $productVariant, array $context): ?int
    {
        return $this->inner->calculateLowestPriceBeforeDiscount($productVariant, $context);
    }
}
