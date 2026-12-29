<?php

declare(strict_types=1);

namespace App\Shop;

use App\Entity\Product\PartNumber;
use App\Entity\Product\Product;
use App\Entity\Product\ProductVariant;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Bundle\OrderBundle\Adder\CartItemAdderInterface;
use Sylius\Bundle\OrderBundle\Factory\AddToCartCommandFactoryInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Core\Model\OrderInterface;
use Sylius\Component\Core\Model\OrderItemInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Sylius\Component\Inventory\Checker\AvailabilityCheckerInterface;
use Sylius\Component\Order\Context\CartContextInterface;
use Sylius\Component\Order\Modifier\OrderItemQuantityModifierInterface;
use Sylius\Resource\Factory\FactoryInterface;
use Symfony\Component\DependencyInjection\Attribute\Autowire;

/**
 * Dodawanie wielu pozycji do koszyka naraz (zestawy, szybkie zamowienie, listy, ponowne zamowienie)
 * oraz rozpoznawanie czesci po dowolnym numerze.
 */
final class CartFiller
{
    public const MAX_LINES = 300;

    /** @param FactoryInterface<OrderItemInterface> $orderItemFactory */
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire(service: 'sylius.factory.order_item')]
        private readonly FactoryInterface $orderItemFactory,
        private readonly CartContextInterface $cartContext,
        private readonly ChannelContextInterface $channelContext,
        private readonly OrderItemQuantityModifierInterface $quantityModifier,
        private readonly AddToCartCommandFactoryInterface $addToCartCommandFactory,
        private readonly CartItemAdderInterface $cartItemAdder,
        private readonly AvailabilityCheckerInterface $availabilityChecker,
    ) {
    }

    /**
     * Znajduje wariant po: kodzie wariantu, kodzie produktu, numerze czesci (OEM/zamiennik/stary/producent)
     * lub atrybucie "nr_katalogowy". Zwraca [wariant|null, liczba dopasowan].
     *
     * @return array{0: ?ProductVariantInterface, 1: int}
     */
    public function resolve(string $number): array
    {
        $number = trim($number);
        if ('' === $number) {
            return [null, 0];
        }

        $variant = $this->entityManager->getRepository(ProductVariant::class)->findOneBy(['code' => $number]);
        if ($variant instanceof ProductVariantInterface && $this->isSellable($variant)) {
            return [$variant, 1];
        }

        $product = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => $number]);
        if ($product instanceof Product && null !== ($v = $this->singleVariant($product))) {
            return [$v, 1];
        }

        $normalized = PartNumber::normalize($number);
        $products = [];
        if ('' !== $normalized) {
            foreach ($this->entityManager->getRepository(PartNumber::class)->findBy(['normalized' => $normalized]) as $partNumber) {
                $products[$partNumber->getProduct()?->getId()] = $partNumber->getProduct();
            }
            $rows = $this->entityManager->createQueryBuilder()
                ->select('IDENTITY(v.subject) AS id', 'v.text AS text')
                ->from(\App\Entity\Product\ProductAttributeValue::class, 'v')->join('v.attribute', 'a')
                ->where('a.code = :code')->andWhere('v.text LIKE :like')
                ->setParameter('code', 'nr_katalogowy')->setParameter('like', '%' . addcslashes(mb_substr($number, 0, 3), '%_') . '%')
                ->getQuery()->getArrayResult();
            foreach ($rows as $row) {
                if (PartNumber::normalize((string) $row['text']) === $normalized) {
                    $products[(int) $row['id']] = $this->entityManager->find(Product::class, (int) $row['id']);
                }
            }
        }

        $variants = array_values(array_filter(array_map(fn (?Product $p): ?ProductVariantInterface => null !== $p ? $this->singleVariant($p) : null, $products)));
        if (1 === count($variants)) {
            return [$variants[0], 1];
        }

        if (count($variants) > 1) {
            // Kilka zamiennikow pod jednym numerem OEM: bierzemy oryginal, a jesli go brak - pierwszy dostepny.
            usort($variants, static fn (ProductVariantInterface $a, ProductVariantInterface $b): int => ((Product::QUALITY_ORIGINAL === $b->getProduct()?->getPartQuality()) <=> (Product::QUALITY_ORIGINAL === $a->getProduct()?->getPartQuality())));

            return [$variants[0], count($variants)];
        }

        return [null, 0];
    }

    /**
     * @param list<array{variant: ProductVariantInterface, quantity: int, label?: string}> $lines
     *
     * @return array{added: list<string>, problems: list<string>}
     */
    public function addMany(array $lines): array
    {
        /** @var OrderInterface $cart */
        $cart = $this->cartContext->getCart();
        $added = [];
        $problems = [];

        foreach (array_slice($lines, 0, self::MAX_LINES) as $line) {
            $variant = $line['variant'];
            $quantity = max(1, min(9999, $line['quantity']));
            $name = $variant->getProduct()?->getName() ?? $variant->getCode();

            if (!$this->isSellable($variant)) {
                $problems[] = sprintf('%s – niedostępny w sklepie', $name);
                continue;
            }
            if (!$this->availabilityChecker->isStockSufficient($variant, $quantity + $this->quantityInCart($cart, $variant))) {
                $problems[] = sprintf('%s – nie mamy %d szt. (zadzwoń, sprawdzimy termin)', $name, $quantity);
                continue;
            }

            /** @var OrderItemInterface $item */
            $item = $this->orderItemFactory->createNew();
            $item->setVariant($variant);
            $this->quantityModifier->modify($item, $quantity);
            $this->cartItemAdder->add($this->addToCartCommandFactory->createWithCartAndCartItem($cart, $item));
            $added[] = sprintf('%s × %d', $name, $quantity);
        }

        return ['added' => $added, 'problems' => $problems];
    }

    public function isSellable(ProductVariantInterface $variant): bool
    {
        $product = $variant->getProduct();

        return $variant->isEnabled() && null !== $product && $product->isEnabled() && $product->hasChannel($this->channelContext->getChannel());
    }

    private function singleVariant(Product $product): ?ProductVariantInterface
    {
        $variants = $product->getEnabledVariants();

        return 1 === $variants->count() && $this->isSellable($variants->first()) ? $variants->first() : null;
    }

    private function quantityInCart(OrderInterface $cart, ProductVariantInterface $variant): int
    {
        $quantity = 0;
        foreach ($cart->getItems() as $item) {
            if ($item->getVariant() === $variant) {
                $quantity += $item->getQuantity();
            }
        }

        return $quantity;
    }
}
