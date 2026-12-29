<?php

declare(strict_types=1);

namespace App\Catalog;

/** Wybrane filtry kategorii, odczytane z adresu (criteria[facets]). Bledne wartosci sa pomijane. */
final class FilterState
{
    public const GROUPS = ['stock', 'machine', 'quality'];

    /**
     * @param array<string, list<string>> $values wybrane opcje wg grupy
     * @param int|null $priceMin w groszach
     * @param int|null $priceMax w groszach
     */
    private function __construct(
        public readonly array $values,
        public readonly ?int $priceMin,
        public readonly ?int $priceMax,
        public readonly bool $promo,
    ) {
    }

    public static function fromQuery(mixed $query): self
    {
        $query = is_array($query) ? $query : [];
        $values = [];
        foreach (self::GROUPS as $group) {
            $selected = array_filter((array) ($query[$group] ?? []), static fn (mixed $v): bool => is_string($v) && '' !== trim($v));
            $values[$group] = array_values(array_unique(array_map('trim', $selected)));
        }

        $min = self::price($query['price_min'] ?? null);
        $max = self::price($query['price_max'] ?? null);
        if (null !== $min && null !== $max && $min > $max) {
            [$min, $max] = [$max, $min];
        }

        return new self($values, $min, $max, '1' === ($query['promo'] ?? null));
    }

    public function isSelected(string $group, string $value): bool
    {
        return in_array($value, $this->values[$group] ?? [], true);
    }

    public function count(): int
    {
        return array_sum(array_map('count', $this->values)) + (int) (null !== $this->priceMin || null !== $this->priceMax) + (int) $this->promo;
    }

    public function without(string $group, ?string $value = null): self
    {
        $values = $this->values;
        if (isset($values[$group])) {
            $values[$group] = array_values(array_filter($values[$group], static fn (string $v): bool => $v !== $value));
        }

        return new self(
            $values,
            'price' === $group ? null : $this->priceMin,
            'price' === $group ? null : $this->priceMax,
            'promo' === $group ? false : $this->promo,
        );
    }

    /** @return array<string, list<string>|string> */
    public function toQuery(): array
    {
        $query = array_filter($this->values);
        if (null !== $this->priceMin) {
            $query['price_min'] = self::formatPrice($this->priceMin);
        }
        if (null !== $this->priceMax) {
            $query['price_max'] = self::formatPrice($this->priceMax);
        }
        if ($this->promo) {
            $query['promo'] = '1';
        }

        return $query;
    }

    /** Kwota do pola formularza: "120" albo "120,50". */
    public static function formatPrice(int $amount): string
    {
        return 0 === $amount % 100 ? (string) intdiv($amount, 100) : number_format($amount / 100, 2, ',', '');
    }

    private static function price(mixed $value): ?int
    {
        if (!is_string($value)) {
            return null;
        }
        $value = str_replace([' ', "\u{a0}", ','], ['', '', '.'], trim($value));

        return 1 === preg_match('/^\d{1,8}(\.\d{1,2})?$/', $value) ? (int) round((float) $value * 100) : null;
    }
}
