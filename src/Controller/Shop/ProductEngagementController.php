<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Product\Product;
use App\Entity\Shop\ProductQuestion;
use App\Entity\Shop\StockAlert;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;

/** Powiadomienie o dostepnosci i pytania o produkt ("czy pasuje do...?"). */
#[Route('/{_locale}/produkt/{code}', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$', 'code' => '[A-Za-z0-9_\-\.]{1,100}'])]
final class ProductEngagementController extends AbstractController
{
    public const CSRF_ALERT = 'agrosello_stock_alert';
    public const CSRF_QUESTION = 'agrosello_product_question';

    public function __construct(private readonly EntityManagerInterface $entityManager)
    {
    }

    #[Route('/powiadom', name: 'app_shop_stock_alert', methods: ['POST'])]
    public function stockAlert(Request $request, string $code): RedirectResponse
    {
        $product = $this->product($code);
        $email = mb_strtolower(trim((string) $request->request->get('email')));

        if (!$this->isCsrfTokenValid(self::CSRF_ALERT, (string) $request->request->get('_token'))) {
            $this->addFlash('error', 'Sesja wygasła – spróbuj ponownie.');
        } elseif (false === filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $this->addFlash('error', 'Podaj poprawny adres e-mail.');
        } else {
            $exists = $this->entityManager->getRepository(StockAlert::class)->findOneBy(['product' => $product, 'email' => $email, 'notifiedAt' => null]);
            if (null === $exists) {
                $this->entityManager->persist(new StockAlert($product, $email, $request->getLocale()));
                $this->entityManager->flush();
            }
            $this->addFlash('success', 'Gotowe – napiszemy, gdy część będzie dostępna.');
        }

        return $this->backToProduct($product, 'powiadom');
    }

    #[Route('/pytanie', name: 'app_shop_product_question', methods: ['POST'])]
    public function question(Request $request, string $code): RedirectResponse
    {
        $product = $this->product($code);
        $name = trim((string) $request->request->get('name'));
        $email = trim((string) $request->request->get('email'));
        $text = trim((string) $request->request->get('question'));

        if ('' !== (string) $request->request->get('website')) {
            return $this->backToProduct($product, 'pytania');
        }
        if (!$this->isCsrfTokenValid(self::CSRF_QUESTION, (string) $request->request->get('_token'))) {
            $this->addFlash('error', 'Sesja wygasła – spróbuj ponownie.');
        } elseif (mb_strlen($name) < 2 || false === filter_var($email, FILTER_VALIDATE_EMAIL) || mb_strlen($text) < 10) {
            $this->addFlash('error', 'Podaj imię, poprawny e-mail i pytanie (min. 10 znaków).');
        } else {
            $this->entityManager->persist(new ProductQuestion($product, mb_substr($name, 0, 80), mb_substr($email, 0, 180), mb_substr($text, 0, 2000)));
            $this->entityManager->flush();
            $this->addFlash('success', 'Dziękujemy! Odpowiemy e-mailem, a odpowiedź pokażemy też tutaj.');
        }

        return $this->backToProduct($product, 'pytania');
    }

    private function product(string $code): Product
    {
        $product = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => $code, 'enabled' => true]);

        return $product instanceof Product ? $product : throw new NotFoundHttpException();
    }

    private function backToProduct(Product $product, string $fragment): RedirectResponse
    {
        return $this->redirect($this->generateUrl('sylius_shop_product_show', ['slug' => $product->getSlug()]) . '#' . $fragment);
    }
}
