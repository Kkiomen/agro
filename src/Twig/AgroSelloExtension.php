<?php

declare(strict_types=1);

namespace App\Twig;

use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Core\Calculator\ProductVariantPricesCalculatorInterface;
use Sylius\Component\Core\Model\ChannelInterface;
use Sylius\Component\Core\Model\ProductInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Sylius\Component\Taxation\Resolver\TaxRateResolverInterface;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/**
 * Helpers for the AgroSello shop theme: net prices, stock status and attribute lookup.
 */
final class AgroSelloExtension extends AbstractExtension
{
    public const STOCK_LOW_THRESHOLD = 5;

    public function __construct(
        private readonly ChannelContextInterface $channelContext,
        private readonly ProductVariantPricesCalculatorInterface $pricesCalculator,
        private readonly TaxRateResolverInterface $taxRateResolver,
        private readonly \App\Shop\Availability $availability,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('agrosello_net_price', $this->netPrice(...)),
            new TwigFunction('agrosello_stock_status', $this->stockStatus(...)),
            new TwigFunction('agrosello_attribute', $this->attribute(...)),
        ];
    }

    /** Net price (in the smallest currency unit) of the variant's current selling price. */
    public function netPrice(?ProductVariantInterface $variant): ?int
    {
        $channel = $this->channelContext->getChannel();
        if (null === $variant || !$channel instanceof ChannelInterface) {
            return null;
        }

        $price = $this->pricesCalculator->calculate($variant, ['channel' => $channel]);
        $zone = $channel->getDefaultTaxZone();
        $rate = null !== $zone ? $this->taxRateResolver->resolve($variant, ['zone' => $zone]) : null;

        if (null === $rate) {
            return $price;
        }

        if ($rate->isIncludedInPrice()) {
            return (int) round($price / (1 + $rate->getAmount()));
        }

        return $price;
    }

    /** One of: "in_stock", "low_stock", "supplier" (orderable from the wholesaler), "out_of_stock". */
    public function stockStatus(?ProductVariantInterface $variant): string
    {
        return $this->availability->of($variant)['status'];
    }

    /** Value of a product attribute by its code, or null if the product does not have it. */
    public function attribute(ProductInterface $product, string $code, ?string $locale = null): ?string
    {
        $value = $product->getAttributeByCodeAndLocale($code, $locale);
        if (null === $value || null === $value->getValue() || '' === $value->getValue()) {
            return null;
        }

        $raw = $value->getValue();

        return \is_scalar($raw) ? (string) $raw : null;
    }
}
