<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use Sylius\Bundle\OrderBundle\Adder\CartItemAdderInterface;
use Sylius\Bundle\OrderBundle\Factory\AddToCartCommandFactoryInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Core\Model\OrderInterface;
use Sylius\Component\Core\Model\OrderItemInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Sylius\Component\Core\Repository\ProductVariantRepositoryInterface;
use Sylius\Component\Inventory\Checker\AvailabilityCheckerInterface;
use Sylius\Component\Order\Context\CartContextInterface;
use Sylius\Component\Order\Modifier\OrderItemQuantityModifierInterface;
use Sylius\Resource\Factory\FactoryInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Attribute\Route;

/**
 * "Do koszyka" straight from a product card: adds a variant with the given quantity and returns to the previous page.
 */
final class QuickAddToCartController extends AbstractController
{
    public const CSRF_TOKEN_ID = 'agrosello_quick_add_to_cart';

    private const MAX_QUANTITY = 9999;

    /**
     * @param ProductVariantRepositoryInterface<ProductVariantInterface> $variantRepository
     * @param FactoryInterface<OrderItemInterface> $orderItemFactory
     */
    public function __construct(
        #[Autowire(service: 'sylius.repository.product_variant')]
        private readonly ProductVariantRepositoryInterface $variantRepository,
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

    #[Route(
        '/{_locale}/koszyk/dodaj',
        name: 'app_shop_quick_add_to_cart',
        requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'],
        methods: ['POST'],
    )]
    public function __invoke(Request $request): RedirectResponse
    {
        $redirect = $this->redirectBack($request);

        if (!$this->isCsrfTokenValid(self::CSRF_TOKEN_ID, (string) $request->request->get('_token'))) {
            $this->addFlash('error', 'Sesja wygasła. Odśwież stronę i spróbuj ponownie.');

            return $redirect;
        }

        $variant = $this->findAvailableVariant((string) $request->request->get('variant'));
        if (null === $variant) {
            $this->addFlash('error', 'Ten produkt jest niedostępny.');

            return $redirect;
        }

        $quantity = max(1, min(self::MAX_QUANTITY, $request->request->getInt('quantity', 1)));
        /** @var OrderInterface $cart */
        $cart = $this->cartContext->getCart();

        if (!$this->availabilityChecker->isStockSufficient($variant, $quantity + $this->quantityInCart($cart, $variant))) {
            $this->addFlash('error', sprintf('Nie mamy tylu sztuk produktu „%s”. Zadzwoń, sprawdzimy termin dostawy.', $variant->getProduct()?->getName()));

            return $redirect;
        }

        /** @var OrderItemInterface $item */
        $item = $this->orderItemFactory->createNew();
        $item->setVariant($variant);
        $this->quantityModifier->modify($item, $quantity);

        $this->cartItemAdder->add($this->addToCartCommandFactory->createWithCartAndCartItem($cart, $item));
        $this->addFlash('success', sprintf('Dodano do koszyka: %s (%d szt.)', $variant->getProduct()?->getName(), $quantity));

        return $redirect;
    }

    private function findAvailableVariant(string $code): ?ProductVariantInterface
    {
        if ('' === $code) {
            return null;
        }

        $variant = $this->variantRepository->findOneBy(['code' => $code]);
        if (!$variant instanceof ProductVariantInterface || !$variant->isEnabled()) {
            return null;
        }

        $product = $variant->getProduct();
        $channel = $this->channelContext->getChannel();
        if (null === $product || !$product->isEnabled() || !$product->hasChannel($channel)) {
            return null;
        }

        return $variant;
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

    private function redirectBack(Request $request): RedirectResponse
    {
        $referer = (string) $request->headers->get('referer', '');
        if ('' !== $referer && parse_url($referer, \PHP_URL_HOST) === $request->getHost()) {
            // Powrot do tej samej pozycji na stronie (np. "#poz-4" w katalogu czesci).
            $fragment = (string) $request->request->get('return_fragment', '');
            if (1 === preg_match('/^[A-Za-z0-9_-]{1,40}$/', $fragment)) {
                $referer = strtok($referer, '#') . '#' . $fragment;
            }

            return new RedirectResponse($referer);
        }

        return $this->redirectToRoute('sylius_shop_cart_summary');
    }
}
