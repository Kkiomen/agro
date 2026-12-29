<?php

declare(strict_types=1);

namespace App\Catalog;

/**
 * Filtrowanie i liczniki dla produktow jednej kategorii.
 * W grupie wystarczy jedna z opcji, miedzy grupami musza pasowac wszystkie. Licznik przy opcji uwzglednia
 * pozostale grupy, czyli mowi, ile produktow zobaczy klient po jej wybraniu.
 *
 * @phpstan-type Row array{id: int, stock: string, quality: ?string, machine: list<string>, price: ?int, promo: bool}
 */
final class Facets
{
    /** @param list<Row> $rows */
    public function __construct(
        private readonly array $rows,
        public readonly FilterState $state,
    ) {
    }

    /** @return list<int> */
    public function matchingIds(): array
    {
        return array_column($this->matching(), 'id');
    }

    /**
     * @return array<string, int> opcja => liczba produktow; takze opcje z zerem, jesli sa w kategorii lub sa wybrane
     */
    public function counts(string $group): array
    {
        $counts = array_fill_keys($this->state->values[$group] ?? [], 0);
        foreach ($this->rows as $row) {
            $counts += array_fill_keys(self::valuesOf($row, $group), 0);
        }
        foreach ($this->matching($group) as $row) {
            foreach (self::valuesOf($row, $group) as $value) {
                ++$counts[$value];
            }
        }

        return $counts;
    }

    public function promoCount(): int
    {
        return count(array_filter($this->matching('promo'), static fn (array $row): bool => $row['promo']));
    }

    public function hasPromo(): bool
    {
        return $this->state->promo || in_array(true, array_column($this->rows, 'promo'), true);
    }

    /** @return array{min: int, max: int}|null zakres cen przy pozostalych filtrach (w groszach) */
    public function priceRange(): ?array
    {
        $prices = array_filter(array_column($this->matching('price'), 'price'), static fn (?int $price): bool => null !== $price);

        return [] === $prices ? null : ['min' => min($prices), 'max' => max($prices)];
    }

    /** @return list<Row> */
    private function matching(?string $skip = null): array
    {
        return array_values(array_filter($this->rows, fn (array $row): bool => $this->matches($row, $skip)));
    }

    /** @param Row $row */
    private function matches(array $row, ?string $skip): bool
    {
        foreach ($this->state->values as $group => $selected) {
            if ($group !== $skip && [] !== $selected && [] === array_intersect($selected, self::valuesOf($row, $group))) {
                return false;
            }
        }
        if ('promo' !== $skip && $this->state->promo && !$row['promo']) {
            return false;
        }
        if ('price' === $skip || (null === $this->state->priceMin && null === $this->state->priceMax)) {
            return true;
        }

        return null !== $row['price']
            && $row['price'] >= ($this->state->priceMin ?? 0)
            && $row['price'] <= ($this->state->priceMax ?? \PHP_INT_MAX);
    }

    /**
     * @param Row $row
     *
     * @return list<string>
     */
    private static function valuesOf(array $row, string $group): array
    {
        return match ($group) {
            'stock' => [$row['stock']],
            'quality' => null !== $row['quality'] ? [$row['quality']] : [],
            'machine' => $row['machine'],
            default => [],
        };
    }
}
