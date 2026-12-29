<?php

declare(strict_types=1);

namespace App\EventListener;

use Sylius\Bundle\UiBundle\Menu\Event\MenuBuilderEvent;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;

/** Dodaje do menu admina pozycje AgroSello (katalogi czesci, zapytania klientow). */
#[AsEventListener(event: 'sylius.menu.admin.main')]
final class AdminMenuListener
{
    public function __invoke(MenuBuilderEvent $event): void
    {
        $catalog = $event->getMenu()->getChild('catalog');
        if (null === $catalog) {
            return;
        }

        $catalog
            ->addChild('agrosello_parts_catalogs', ['route' => 'app_admin_catalog_index', 'extras' => ['routes' => [
                ['route' => 'app_admin_catalog_machine'],
                ['route' => 'app_admin_catalog_machine_create'],
                ['route' => 'app_admin_catalog_machine_update'],
                ['route' => 'app_admin_catalog_assembly'],
            ]]])
            ->setLabel('Katalogi części (rysunki)')
            ->setLabelAttribute('icon', 'tabler:book-2');

        $catalog->addChild('agrosello_fitments', ['route' => 'app_admin_fitments', 'extras' => ['routes' => [['route' => 'app_admin_fitment_product']]]])
            ->setLabel('Dopasowanie części')->setLabelAttribute('icon', 'tabler:checklist');

        $catalog->addChild('agrosello_kits', ['route' => 'app_admin_kits', 'extras' => ['routes' => [['route' => 'app_admin_kit_create'], ['route' => 'app_admin_kit_update']]]])
            ->setLabel('Zestawy serwisowe')->setLabelAttribute('icon', 'tabler:package');

        $customers = $event->getMenu()->getChild('customers');
        if (null !== $customers) {
            $customers->addChild('agrosello_inquiries', ['route' => 'app_admin_inquiries', 'extras' => ['routes' => [['route' => 'app_admin_inquiry']]]])
                ->setLabel('Zapytania o części')->setLabelAttribute('icon', 'tabler:camera');
            $customers->addChild('agrosello_questions', ['route' => 'app_admin_questions'])
                ->setLabel('Pytania o produkty')->setLabelAttribute('icon', 'tabler:message-question');
            $customers->addChild('agrosello_stock_alerts', ['route' => 'app_admin_stock_alerts'])
                ->setLabel('Czekają na dostawę')->setLabelAttribute('icon', 'tabler:bell');
            $customers->addChild('agrosello_b2b', ['route' => 'app_admin_b2b_requests'])
                ->setLabel('Wnioski firmowe')->setLabelAttribute('icon', 'tabler:building');
        }
    }
}
