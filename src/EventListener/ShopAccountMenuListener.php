<?php

declare(strict_types=1);

namespace App\EventListener;

use Sylius\Bundle\UiBundle\Menu\Event\MenuBuilderEvent;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;

#[AsEventListener(event: 'sylius.menu.shop.account')]
final class ShopAccountMenuListener
{
    public function __invoke(MenuBuilderEvent $event): void
    {
        $menu = $event->getMenu();
        $menu->addChild('agrosello_garage', ['route' => 'app_shop_garage'])->setLabel('Moje maszyny')->setLabelAttribute('icon', 'tabler:tractor');
        $menu->addChild('agrosello_lists', ['route' => 'app_shop_account_lists'])->setLabel('Listy zakupowe')->setLabelAttribute('icon', 'tabler:bookmarks');
        $menu->addChild('agrosello_quick_order', ['route' => 'app_shop_quick_order'])->setLabel('Szybkie zamówienie')->setLabelAttribute('icon', 'tabler:list-check');
        $menu->addChild('agrosello_b2b', ['route' => 'app_shop_b2b'])->setLabel('Konto firmowe')->setLabelAttribute('icon', 'tabler:building');
    }
}
