<?php

declare(strict_types=1);

namespace App\Twig\Component;

use App\Entity\Product\Product;
use Sylius\Bundle\ShopBundle\Twig\Component\Product\ListComponent;
use Symfony\Component\DependencyInjection\Attribute\AutoconfigureTag;
use Symfony\UX\TwigComponent\Attribute\ExposeInTemplate;

/** Lista "Promocje": tylko produkty z cena nizsza niz poprzednia (domyslna lista Syliusa pokazuje po prostu najnowsze). */
#[AutoconfigureTag('sylius.twig_component', ['key' => 'agrosello:promotions'])]
final class PromotionListComponent extends ListComponent
{
    /** @return array<Product> */
    #[ExposeInTemplate(name: 'latest_products')]
    public function getLatestProducts(): array
    {
        $channel = $this->channelContext->getChannel();
        $products = $this->productRepository->createQueryBuilder('p')
            ->distinct()
            ->join('p.variants', 'v', 'WITH', 'v.enabled = true')
            ->join('v.channelPricings', 'c', 'WITH', 'c.channelCode = :code AND c.price < c.originalPrice')
            ->where('p.enabled = true')->andWhere(':channel MEMBER OF p.channels')
            ->orderBy('p.id', 'DESC')
            ->setParameter('code', $channel->getCode())->setParameter('channel', $channel)
            ->setMaxResults($this->limit)
            ->getQuery()->getResult();

        return $products;
    }
}
