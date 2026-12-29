<?php

declare(strict_types=1);

namespace App\Catalog;

use App\Entity\Product\ProductVariant;
use App\Pricing\GroupDiscount;
use App\Shop\Availability;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Core\Model\ChannelInterface;
use Sylius\Component\Core\Repository\ProductRepositoryInterface;
use Sylius\Component\Locale\Context\LocaleContextInterface;
use Sylius\Component\Taxonomy\Repository\TaxonRepositoryInterface;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\Request;

/** Dane do filtrow kategorii: te same produkty, ceny i dostepnosc, ktore klient widzi na kartach. */
final class CategoryFilters
{
    private const CACHE_KEY = '_agrosello_category_facets';

    public function __construct(
        #[Autowire(service: 'sylius.repository.product')]
        private readonly ProductRepositoryInterface $products,
        #[Autowire(service: 'sylius.repository.taxon')]
        private readonly TaxonRepositoryInterface $taxons,
        private readonly EntityManagerInterface $entityManager,
        private readonly ChannelContextInterface $channelContext,
        private readonly LocaleContextInterface $localeContext,
        private readonly Availability $availability,
        private readonly GroupDiscount $groupDiscount,
        #[Autowire('%sylius_shop.product_grid.include_all_descendants%')]
        private readonly bool $includeAllDescendants,
    ) {
    }

    public function forRequest(Request $request): Facets
    {
        $facets = $request->attributes->get(self::CACHE_KEY);
        if (!$facets instanceof Facets) {
            $criteria = $request->query->all()['criteria'] ?? [];
            $criteria = is_array($criteria) ? $criteria : [];
            $search = $criteria['search'] ?? null;
            $search = is_array($search) ? ($search['value'] ?? '') : $search;

            $facets = new Facets(
                $this->rows((string) $request->attributes->get('slug'), is_string($search) ? trim($search) : ''),
                FilterState::fromQuery($criteria['facets'] ?? null),
            );
            $request->attributes->set(self::CACHE_KEY, $facets);
        }

        return $facets;
    }

    /** @return list<array{id: int, stock: string, quality: ?string, machine: list<string>, price: ?int, promo: bool}> */
    private function rows(string $slug, string $search): array
    {
        $locale = $this->localeContext->getLocaleCode();
        $taxon = $this->taxons->findOneBySlug($slug, $locale);
        if (null === $taxon) {
            return [];
        }
        /** @var ChannelInterface $channel */
        $channel = $this->channelContext->getChannel();

        // Niepuste sortowanie = bez dodatkowego zlaczenia po pozycji, ktorego tu nie potrzebujemy.
        $query = $this->products->createShopListQueryBuilder($channel, $taxon, $locale, ['name' => 'asc'], $this->includeAllDescendants)
            ->select('DISTINCT o.id AS id, o.partQuality AS quality');
        if ('' !== $search) {
            $query->andWhere('translation.name LIKE :facetSearch OR o.code LIKE :facetSearch')->setParameter('facetSearch', '%' . $search . '%');
        }
        $products = array_column($query->getQuery()->getArrayResult(), 'quality', 'id');
        if ([] === $products) {
            return [];
        }

        $offers = $this->offers(array_keys($products), $channel);
        $machines = $this->machines(array_keys($products));
        $rows = [];
        foreach ($products as $id => $quality) {
            $rows[] = ['id' => $id, 'quality' => $quality, 'machine' => $machines[$id] ?? []]
                + ($offers[$id] ?? ['stock' => 'out_of_stock', 'price' => null, 'promo' => false]);
        }

        return $rows;
    }

    /**
     * Cena i dostepnosc pierwszego aktywnego wariantu - tego, ktory pokazuje karta produktu.
     *
     * @param list<int> $ids
     *
     * @return array<int, array{stock: string, price: ?int, promo: bool}>
     */
    private function offers(array $ids, ChannelInterface $channel): array
    {
        /** @var list<ProductVariant> $variants */
        $variants = $this->entityManager->createQueryBuilder()
            ->select('v', 'pricing')
            ->from(ProductVariant::class, 'v')
            ->leftJoin('v.channelPricings', 'pricing')
            ->where('v.product IN (:ids)')
            ->andWhere('v.enabled = true')
            ->orderBy('v.position', 'ASC')
            ->addOrderBy('v.id', 'ASC')
            ->setParameter('ids', $ids)
            ->getQuery()
            ->getResult();

        $offers = [];
        foreach ($variants as $variant) {
            $id = (int) $variant->getProduct()?->getId();
            if (isset($offers[$id])) {
                continue;
            }
            $pricing = $variant->getChannelPricingForChannel($channel);
            $price = $pricing?->getPrice();
            $status = $this->availability->of($variant)['status'];
            $offers[$id] = [
                'stock' => 'low_stock' === $status ? 'in_stock' : $status,
                'price' => null !== $price ? $this->groupDiscount->apply($price, []) : null,
                'promo' => null !== $price && ($pricing->getOriginalPrice() ?? 0) > $price,
            ];
        }

        return $offers;
    }

    /**
     * Maszyny z atrybutu "pasuje_do" (lista po przecinku).
     *
     * @param list<int> $ids
     *
     * @return array<int, list<string>>
     */
    private function machines(array $ids): array
    {
        $rows = $this->products->createQueryBuilder('p')
            ->select('p.id AS id, value.text AS machines')
            ->innerJoin('p.attributes', 'value')
            ->innerJoin('value.attribute', 'attribute')
            ->where('p.id IN (:ids)')
            ->andWhere('attribute.code = :code')
            ->setParameter('ids', $ids)
            ->setParameter('code', 'pasuje_do')
            ->getQuery()
            ->getArrayResult();

        $machines = [];
        foreach ($rows as $row) {
            $names = array_filter(array_map('trim', explode(',', (string) $row['machines'])), static fn (string $name): bool => '' !== $name);
            $machines[$row['id']] = array_values(array_unique([...$machines[$row['id']] ?? [], ...$names]));
        }

        return $machines;
    }
}
