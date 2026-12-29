<?php

declare(strict_types=1);

namespace App\Twig;

use Sylius\Component\Taxonomy\Repository\TaxonRepositoryInterface;
use App\Catalog\CategoryFilters;
use App\Catalog\FilterState;
use App\Entity\Product\Product;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\RequestStack;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/** Filtry na stronie kategorii: grupy z licznikami, wybrane filtry i adresy do ich usuwania. */
final class CategoryFiltersExtension extends AbstractExtension
{
    private const STOCK = ['in_stock' => 'Dostępne od ręki', 'supplier' => 'U dostawcy – na zamówienie', 'out_of_stock' => 'Chwilowo brak'];

    private const TITLES = ['stock' => 'Dostępność', 'machine' => 'Pasuje do', 'quality' => 'Jakość części'];

    public function __construct(
        private readonly CategoryFilters $filters,
        private readonly RequestStack $requestStack,
        #[Autowire(service: 'sylius.repository.taxon')]
        private readonly TaxonRepositoryInterface $taxonRepository,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('agrosello_category_filters', $this->view(...)),
            new TwigFunction('agrosello_category_name', $this->categoryName(...)),
        ];
    }

    /** Nazwa ogladanej kategorii - do tytulu karty przegladarki. */
    public function categoryName(): ?string
    {
        $request = $this->requestStack->getMainRequest();
        $slug = $request?->attributes->get('slug');

        return is_string($slug) ? $this->taxonRepository->findOneBySlug($slug, $request->getLocale())?->getName() : null;
    }

    /** @return array<string, mixed>|null */
    public function view(): ?array
    {
        $request = $this->requestStack->getMainRequest();
        if (null === $request || 'sylius_shop_product_index' !== $request->attributes->get('_route')) {
            return null;
        }

        $facets = $this->filters->forRequest($request);
        $state = $facets->state;
        $groups = [];
        $chips = [];
        foreach (self::TITLES as $group => $title) {
            $counts = $facets->counts($group);
            $labels = match ($group) {
                'stock' => self::STOCK,
                'quality' => Product::QUALITIES,
                default => array_combine(array_map('strval', array_keys($counts)), array_map('strval', array_keys($counts))),
            };
            if ('machine' === $group) {
                uksort($labels, strnatcasecmp(...));
            }

            $options = [];
            foreach ($labels as $value => $label) {
                $value = (string) $value;
                if (!isset($counts[$value])) {
                    continue;
                }
                $selected = $state->isSelected($group, $value);
                $options[] = ['value' => $value, 'label' => $label, 'count' => $counts[$value], 'selected' => $selected];
                if ($selected) {
                    $chips[] = ['label' => $label, 'query' => $this->query($request, $state->without($group, $value))];
                }
            }
            // Jedna opcja niczego nie zaweza - nie zajmujemy nia miejsca.
            if (count($options) > 1 || [] !== $state->values[$group]) {
                $groups[] = ['name' => $group, 'title' => $title, 'options' => $options];
            }
        }

        if (null !== $state->priceMin || null !== $state->priceMax) {
            $label = trim((null !== $state->priceMin ? 'od ' . FilterState::formatPrice($state->priceMin) . ' ' : '') . (null !== $state->priceMax ? 'do ' . FilterState::formatPrice($state->priceMax) : ''));
            $chips[] = ['label' => 'Cena ' . $label . ' zł', 'query' => $this->query($request, $state->without('price'))];
        }
        if ($state->promo) {
            $chips[] = ['label' => 'Promocje', 'query' => $this->query($request, $state->without('promo'))];
        }

        $range = $facets->priceRange();

        return [
            'groups' => $groups,
            'chips' => $chips,
            'count' => $state->count(),
            'total' => count($facets->matchingIds()),
            'promo' => $facets->hasPromo() ? ['count' => $facets->promoCount(), 'selected' => $state->promo] : null,
            'price' => [
                'min' => null !== $state->priceMin ? FilterState::formatPrice($state->priceMin) : '',
                'max' => null !== $state->priceMax ? FilterState::formatPrice($state->priceMax) : '',
                // Podpowiedz w polach: pelne zlote, zaokraglone na zewnatrz zakresu.
                'from' => null !== $range ? (int) floor($range['min'] / 100) : null,
                'to' => null !== $range ? (int) ceil($range['max'] / 100) : null,
            ],
            'query' => $state->toQuery(),
            'clear' => $this->query($request, FilterState::fromQuery(null)),
        ];
    }

    /**
     * Biezace parametry adresu z innym zestawem filtrow (bez numeru strony).
     *
     * @return array<string, mixed>
     */
    private function query(Request $request, FilterState $state): array
    {
        $query = $request->query->all();
        unset($query['page']);
        $criteria = is_array($query['criteria'] ?? null) ? $query['criteria'] : [];
        $criteria['facets'] = $state->toQuery();
        $query['criteria'] = array_filter($criteria);

        return array_filter($query);
    }
}
