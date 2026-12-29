<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/** Wejscie do list zakupowych z naglowka i menu: zalogowany trafia do swoich list, gosc widzi, jak to dziala. */
final class ListsLandingController extends AbstractController
{
    #[Route('/{_locale}/listy-zakupowe', name: 'app_shop_lists', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'], methods: ['GET'])]
    public function __invoke(): Response
    {
        return $this->isGranted('ROLE_USER')
            ? $this->redirectToRoute('app_shop_account_lists')
            : $this->render('shop/lists/landing.html.twig');
    }
}
