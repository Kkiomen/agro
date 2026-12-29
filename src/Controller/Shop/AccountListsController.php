<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Customer\Customer;
use App\Entity\Product\Product;
use App\Entity\Shop\ShoppingList;
use App\Shop\CartFiller;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Core\Model\OrderInterface;
use Sylius\Component\Core\Repository\OrderRepositoryInterface;
use Sylius\Component\Customer\Context\CustomerContextInterface;
use Sylius\Component\Order\Context\CartContextInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;

/** Konto: listy zakupowe, zapis koszyka jako listy i ponowne zamowienie. Sciezki /account/* wymagaja logowania. */
#[Route('/{_locale}/account', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class AccountListsController extends AbstractController
{
    private const CSRF = 'agrosello_lists';

    /** @param OrderRepositoryInterface<OrderInterface> $orderRepository */
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly CustomerContextInterface $customerContext,
        private readonly CartContextInterface $cartContext,
        private readonly CartFiller $cartFiller,
        #[Autowire(service: 'sylius.repository.order')]
        private readonly OrderRepositoryInterface $orderRepository,
    ) {
    }

    #[Route('/listy-zakupowe', name: 'app_shop_account_lists', methods: ['GET'])]
    public function index(): Response
    {
        // Grupy po kliencie warsztatu; w grupie i miedzy grupami najpierw ostatnio zmieniane, listy wlasne na koncu.
        $groups = [];
        $own = [];
        foreach ($this->entityManager->getRepository(ShoppingList::class)->findBy(['customer' => $this->customer()], ['updatedAt' => 'DESC']) as $list) {
            if (null === $list->getClientName()) {
                $own[] = $list;
                continue;
            }
            $key = mb_strtolower($list->getClientName());
            $groups[$key] ??= ['client' => $list->getClientName(), 'lists' => []];
            $groups[$key]['lists'][] = $list;
        }
        if ([] !== $own) {
            $groups[] = ['client' => null, 'lists' => $own];
        }

        return $this->render('shop/account/lists.html.twig', ['groups' => array_values($groups), 'csrf_id' => self::CSRF]);
    }

    #[Route('/listy-zakupowe/nowa', name: 'app_shop_account_list_create', methods: ['POST'])]
    public function create(Request $request): RedirectResponse
    {
        $this->checkCsrf($request);
        $list = $this->newList($request, 'Moja lista');
        $this->entityManager->flush();
        $this->addFlash('success', sprintf('Utworzono listę zakupową „%s”. Dodawaj do niej części przyciskiem „Dodaj do listy zakupowej” przy produkcie.', $list->getName()));

        return $this->redirectToRoute('app_shop_account_lists', ['_fragment' => 'lista-' . $list->getId()]);
    }

    #[Route('/listy-zakupowe/z-koszyka', name: 'app_shop_account_list_from_cart', methods: ['POST'])]
    public function fromCart(Request $request): RedirectResponse
    {
        $this->checkCsrf($request);
        /** @var OrderInterface $cart */
        $cart = $this->cartContext->getCart();
        if ($cart->getItems()->isEmpty()) {
            $this->addFlash('error', 'Koszyk jest pusty.');

            return $this->redirectToRoute('sylius_shop_cart_summary');
        }
        $list = $this->newList($request, 'Koszyk z ' . date('d.m.Y'));
        foreach ($cart->getItems() as $item) {
            if ($item->getProduct() instanceof Product) {
                $list->addProduct($item->getProduct(), $item->getQuantity());
            }
        }
        $this->entityManager->flush();
        $this->addFlash('success', sprintf('Zapisano listę zakupową „%s”.', $list->getName()));

        return $this->redirectToRoute('app_shop_account_lists', ['_fragment' => 'lista-' . $list->getId()]);
    }

    /** Gosc klika "Zaloguj sie" w okienku listy: po zalogowaniu wraca do towaru z otwartym okienkiem. */
    #[Route('/listy-zakupowe/wybierz', name: 'app_shop_account_list_pick', methods: ['GET'])]
    public function pick(Request $request): RedirectResponse
    {
        $product = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => (string) $request->query->get('product'), 'enabled' => true]);

        return $product instanceof Product && null !== $product->getSlug()
            ? $this->redirectToRoute('sylius_shop_product_show', ['slug' => $product->getSlug(), '_fragment' => 'dodaj-do-listy'])
            : $this->redirectToRoute('app_shop_account_lists');
    }

    #[Route('/listy-zakupowe/dodaj-produkt', name: 'app_shop_account_list_add_product', methods: ['POST'])]
    public function addProduct(Request $request): Response
    {
        $this->checkCsrf($request);
        $product = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => (string) $request->request->get('product')]);
        if (!$product instanceof Product) {
            throw new NotFoundHttpException();
        }
        $listId = $request->request->getInt('list');
        $list = $listId > 0 ? ($this->list($listId) ?? throw new NotFoundHttpException()) : $this->newList($request, 'Moja lista');
        $list->addProduct($product, max(1, min(9999, $request->request->getInt('quantity', 1))));
        $this->entityManager->flush();
        $message = sprintf('Dodano „%s” do listy zakupowej „%s”.', $product->getName(), $list->getName());

        if ($request->isXmlHttpRequest()) {
            $forWhom = implode(' · ', array_filter([$list->getClientName(), $list->getVehicle()]));

            return $this->json(['message' => $message, 'list' => [
                'id' => $list->getId(),
                'name' => $list->getName(),
                'forWhom' => str_replace(' · ', ' – ', $forWhom) !== $list->getName() ? $forWhom : '',
                'url' => $this->generateUrl('app_shop_account_lists', ['_fragment' => 'lista-' . $list->getId()]),
            ]]);
        }

        $this->addFlash('success', $message);

        $referer = (string) $request->headers->get('referer');

        return '' !== $referer && parse_url($referer, PHP_URL_HOST) === $request->getHost() ? $this->redirect($referer) : $this->redirectToRoute('app_shop_account_lists');
    }

    #[Route('/listy-zakupowe/{id}', name: 'app_shop_account_list_update', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function update(Request $request, int $id): RedirectResponse
    {
        $this->checkCsrf($request);
        $list = $this->list($id) ?? throw new NotFoundHttpException();
        $action = (string) $request->request->get('action');

        if ('delete' === $action) {
            $this->entityManager->remove($list);
            $this->entityManager->flush();
            $this->addFlash('success', 'Usunięto listę.');

            return $this->redirectToRoute('app_shop_account_lists');
        }

        if ('save' === $action) {
            $name = trim((string) $request->request->get('name'));
            if ('' !== $name) { $list->setName(mb_substr($name, 0, 120)); }
            $list->assignTo((string) $request->request->get('client'), (string) $request->request->get('vehicle'));
            $quantities = (array) $request->request->all('qty');
            foreach ($list->getItems()->toArray() as $item) {
                $qty = (int) ($quantities[$item->getId()] ?? $item->getQuantity());
                $qty <= 0 ? $list->removeItem($item) : $item->setQuantity($qty);
            }
            $list->touch();
            $this->entityManager->flush();
            $this->addFlash('success', 'Zapisano listę.');

            return $this->redirectToRoute('app_shop_account_lists', ['_fragment' => 'lista-' . $id]);
        }

        // "cart" - cala lista do koszyka
        $lines = [];
        foreach ($list->getItems() as $item) {
            $variant = $item->getProduct()->getEnabledVariants()->first();
            if (false !== $variant) {
                $lines[] = ['variant' => $variant, 'quantity' => $item->getQuantity()];
            }
        }

        return $this->afterAdding($this->cartFiller->addMany($lines));
    }

    #[Route('/zamowienia/{number}/zamow-ponownie', name: 'app_shop_account_reorder', requirements: ['number' => '[A-Za-z0-9_-]+'], methods: ['POST'])]
    public function reorder(Request $request, string $number): RedirectResponse
    {
        $this->checkCsrf($request);
        $order = $this->orderRepository->findOneBy(['number' => $number, 'customer' => $this->customer()]);
        if (!$order instanceof OrderInterface) {
            throw new NotFoundHttpException();
        }
        $lines = [];
        foreach ($order->getItems() as $item) {
            if (null !== $item->getVariant()) {
                $lines[] = ['variant' => $item->getVariant(), 'quantity' => $item->getQuantity()];
            }
        }

        return $this->afterAdding($this->cartFiller->addMany($lines));
    }

    /** @param array{added: list<string>, problems: list<string>} $result */
    private function afterAdding(array $result): RedirectResponse
    {
        if ([] !== $result['added']) {
            $this->addFlash('success', sprintf('Dodano do koszyka: %d poz.', count($result['added'])));
        }
        foreach ($result['problems'] as $problem) {
            $this->addFlash('error', $problem);
        }

        return $this->redirectToRoute('sylius_shop_cart_summary');
    }

    /** Nowa lista z pol formularza: nazwa, klient, auto/maszyna. */
    private function newList(Request $request, string $fallbackName): ShoppingList
    {
        $client = (string) $request->request->get('client');
        $vehicle = (string) $request->request->get('vehicle');
        $name = mb_substr(trim((string) $request->request->get('name')), 0, 120);
        $list = new ShoppingList($this->customer(), '' !== $name ? $name : ShoppingList::nameFor($client, $vehicle, $fallbackName));
        $list->assignTo($client, $vehicle);
        $this->entityManager->persist($list);

        return $list;
    }

    private function list(int $id): ?ShoppingList
    {
        return $this->entityManager->getRepository(ShoppingList::class)->findOneBy(['id' => $id, 'customer' => $this->customer()]);
    }

    private function customer(): Customer
    {
        $customer = $this->customerContext->getCustomer();
        if (!$customer instanceof Customer || null === $customer->getUser()) {
            throw $this->createAccessDeniedException();
        }

        return $customer;
    }

    private function checkCsrf(Request $request): void
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Sesja wygasła – odśwież stronę.');
        }
    }
}
