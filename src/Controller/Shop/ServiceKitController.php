<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Shop\ServiceKit;
use App\Shop\CartFiller;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/{_locale}/zestawy-serwisowe', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class ServiceKitController extends AbstractController
{
    private const CSRF = 'agrosello_kit';

    public function __construct(private readonly EntityManagerInterface $entityManager, private readonly CartFiller $cartFiller)
    {
    }

    #[Route('', name: 'app_shop_kits', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('shop/kits/index.html.twig', [
            'kits' => $this->entityManager->getRepository(ServiceKit::class)->findBy(['enabled' => true], ['position' => 'ASC', 'name' => 'ASC']),
        ]);
    }

    #[Route('/{slug}', name: 'app_shop_kit', requirements: ['slug' => '[a-z0-9\-]+'], methods: ['GET'])]
    public function show(string $slug): Response
    {
        return $this->render('shop/kits/show.html.twig', ['kit' => $this->kit($slug), 'csrf_id' => self::CSRF]);
    }

    #[Route('/{slug}/do-koszyka', name: 'app_shop_kit_add', requirements: ['slug' => '[a-z0-9\-]+'], methods: ['POST'])]
    public function add(Request $request, string $slug): RedirectResponse
    {
        $kit = $this->kit($slug);
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            $this->addFlash('error', 'Sesja wygasła – spróbuj ponownie.');

            return $this->redirectToRoute('app_shop_kit', ['slug' => $slug]);
        }

        $sets = max(1, min(50, $request->request->getInt('sets', 1)));
        $lines = [];
        foreach ($kit->getItems() as $item) {
            $variant = $item->getProduct()->getEnabledVariants()->first();
            if (false !== $variant) {
                $lines[] = ['variant' => $variant, 'quantity' => $item->getQuantity() * $sets];
            }
        }
        $result = $this->cartFiller->addMany($lines);

        if ([] === $result['problems']) {
            $this->addFlash('success', sprintf('Dodano zestaw „%s” do koszyka%s.', $kit->getName(), $kit->getDiscountPercent() > 0 ? sprintf(' – rabat %s%% naliczymy w koszyku', rtrim(rtrim(number_format($kit->getDiscountPercent(), 2, ',', ''), '0'), ',')) : ''));

            return $this->redirectToRoute('sylius_shop_cart_summary');
        }

        $this->addFlash('error', 'Nie wszystko udało się dodać: ' . implode('; ', $result['problems']) . '. Rabat zestawu działa tylko przy komplecie.');

        return $this->redirectToRoute('app_shop_kit', ['slug' => $slug]);
    }

    private function kit(string $slug): ServiceKit
    {
        $kit = $this->entityManager->getRepository(ServiceKit::class)->findOneBy(['slug' => $slug, 'enabled' => true]);

        return $kit instanceof ServiceKit ? $kit : throw new NotFoundHttpException();
    }
}
