<?php

declare(strict_types=1);

namespace App\Grid;

use App\Catalog\CategoryFilters;
use App\Catalog\FilterState;
use Sylius\Component\Grid\Data\DataSourceInterface;
use Sylius\Component\Grid\Filtering\FilterInterface;
use Symfony\Component\DependencyInjection\Attribute\AutoconfigureTag;
use Symfony\Component\Form\Extension\Core\Type\HiddenType;
use Symfony\Component\HttpFoundation\RequestStack;

/** Zaweza liste produktow kategorii do wybranych filtrow - sortowanie i stronicowanie zostaja po stronie siatki. */
#[AutoconfigureTag('sylius.grid_filter', ['type' => 'agrosello_category_facets', 'form_type' => HiddenType::class])]
final class CategoryFacetsFilter implements FilterInterface
{
    public function __construct(
        private readonly CategoryFilters $filters,
        private readonly RequestStack $requestStack,
    ) {
    }

    public function apply(DataSourceInterface $dataSource, string $name, $data, array $options): void
    {
        $request = $this->requestStack->getCurrentRequest();
        if (null === $request || 0 === FilterState::fromQuery($data)->count()) {
            return;
        }

        $dataSource->restrict($dataSource->getExpressionBuilder()->in('id', $this->filters->forRequest($request)->matchingIds() ?: [0]));
    }
}
