<?php

declare(strict_types=1);

namespace App\Pricing;

use Sylius\Component\Core\Calculator\CatalogPricesCalculatorInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Symfony\Component\DependencyInjection\Attribute\AsDecorator;
use Symfony\Component\DependencyInjection\Attribute\AutowireDecorated;

/** Ta sama cena grupowa na kartach produktow i stronie produktu (Sylius liczy je osobnym kalkulatorem). */
#[AsDecorator('sylius.calculator.product_variant_catalog_price')]
final class CustomerGroupCatalogPriceCalculator implements CatalogPricesCalculatorInterface
{
    public function __construct(
        #[AutowireDecorated] private readonly CatalogPricesCalculatorInterface $inner,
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
