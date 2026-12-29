<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Shop\RepairGuides;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;

/** Krotkie poradniki dla klientow (tresc w szablonach templates/shop/guides/articles/*). */
#[Route('/{_locale}/poradniki', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class GuideController extends AbstractController
{
    public const GUIDES = [
        'jak-znalezc-numer-czesci' => ['title' => 'Jak znaleźć numer części, żeby zamówić właściwą', 'lead' => 'Gdzie szukać numeru na starej części, czym różni się numer OEM od zamiennika i co zrobić, gdy numer jest nieczytelny.', 'icon' => 'tabler:hash', 'minutes' => 4],
        'tabliczka-znamionowa' => ['title' => 'Tabliczka znamionowa ciągnika – gdzie jest i co z niej odczytać', 'lead' => 'Model, rocznik, numer seryjny i numer silnika – cztery dane, które przyspieszają dobór każdej części.', 'icon' => 'tabler:id', 'minutes' => 3],
        'kiedy-wymieniac-filtry' => ['title' => 'Kiedy wymieniać filtry i olej w ciągniku', 'lead' => 'Orientacyjne terminy wymiany filtrów oleju, paliwa, powietrza i hydrauliki oraz objawy, że trzeba zrobić to wcześniej.', 'icon' => 'tabler:filter', 'minutes' => 5],
    ];

    #[Route('', name: 'app_shop_guides', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('shop/guides/index.html.twig', ['guides' => self::GUIDES, 'repairs' => RepairGuides::GUIDES]);
    }

    #[Route('/{slug}', name: 'app_shop_guide', requirements: ['slug' => '[a-z0-9\-]+'], methods: ['GET'])]
    public function show(string $slug): Response
    {
        $group = isset(RepairGuides::GUIDES[$slug]) ? RepairGuides::GUIDES : self::GUIDES;
        $guide = $group[$slug] ?? throw new NotFoundHttpException();

        return $this->render('shop/guides/show.html.twig', ['slug' => $slug, 'guide' => $guide, 'guides' => $group]);
    }
}
