<?php

declare(strict_types=1);

namespace App\Tests\Unit\Catalog;

use App\Catalog\Facets;
use App\Catalog\FilterState;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

final class FacetsTest extends TestCase
{
    /** @param array<string, mixed> $query */
    private static function facets(array $query): Facets
    {
        return new Facets([
            ['id' => 1, 'stock' => 'in_stock', 'quality' => 'original', 'machine' => ['C-330', 'C-360'], 'price' => 10000, 'promo' => true],
            ['id' => 2, 'stock' => 'supplier', 'quality' => 'economy', 'machine' => ['C-360'], 'price' => 5000, 'promo' => false],
            ['id' => 3, 'stock' => 'in_stock', 'quality' => 'economy', 'machine' => ['MTZ'], 'price' => 20000, 'promo' => false],
            ['id' => 4, 'stock' => 'out_of_stock', 'quality' => null, 'machine' => [], 'price' => null, 'promo' => false],
        ], FilterState::fromQuery($query));
    }

    /** @return iterable<string, array{array<string, mixed>, list<int>}> */
    public static function selections(): iterable
    {
        yield 'bez filtrow' => [[], [1, 2, 3, 4]];
        yield 'opcje w grupie: dowolna' => [['machine' => ['C-330', 'MTZ']], [1, 3]];
        yield 'miedzy grupami: wszystkie' => [['machine' => ['C-360'], 'quality' => ['economy']], [2]];
        yield 'cena wlacznie z granicami' => [['price_min' => '50', 'price_max' => '100,00'], [1, 2]];
        yield 'zamienione granice ceny' => [['price_min' => '100', 'price_max' => '50'], [1, 2]];
        yield 'produkt bez ceny odpada przy filtrze ceny' => [['price_min' => '0'], [1, 2, 3]];
        yield 'promocja' => [['promo' => '1'], [1]];
        yield 'nieznana opcja nic nie znajduje' => [['quality' => ['zloty']], []];
    }

    /**
     * @param array<string, mixed> $query
     * @param list<int> $expected
     */
    #[DataProvider('selections')]
    public function testMatching(array $query, array $expected): void
    {
        self::assertSame($expected, self::facets($query)->matchingIds());
    }

    public function testCountsIgnoreOwnGroupButRespectOthers(): void
    {
        $facets = self::facets(['machine' => ['C-360'], 'quality' => ['original']]);

        self::assertEquals(['original' => 1, 'economy' => 1], $facets->counts('quality'));
        self::assertEquals(['C-330' => 1, 'C-360' => 1, 'MTZ' => 0], $facets->counts('machine'));
    }

    public function testPriceRangeIgnoresPriceFilterOnly(): void
    {
        self::assertSame(['min' => 5000, 'max' => 20000], self::facets(['price_max' => '60'])->priceRange());
        self::assertSame(['min' => 5000, 'max' => 10000], self::facets(['machine' => ['C-360'], 'price_max' => '60'])->priceRange());
        self::assertNull(self::facets(['stock' => ['out_of_stock']])->priceRange());
    }

    public function testMalformedQueryIsIgnored(): void
    {
        foreach (['tekst', null, ['stock' => [['x']], 'machine' => [''], 'price_min' => ['1'], 'price_max' => '-5', 'promo' => ['1']]] as $query) {
            self::assertSame(0, FilterState::fromQuery($query)->count());
        }
    }

    public function testQueryRoundTripAndRemoval(): void
    {
        $query = ['stock' => ['in_stock'], 'machine' => ['C-330', 'C-360'], 'price_min' => '10', 'price_max' => '99,90', 'promo' => '1'];
        $state = FilterState::fromQuery($query);

        self::assertEquals($query, $state->toQuery());
        self::assertSame(5, $state->count());
        self::assertSame(['C-360'], $state->without('machine', 'C-330')->values['machine']);
        self::assertSame(['stock' => ['in_stock'], 'machine' => ['C-330', 'C-360'], 'promo' => '1'], $state->without('price')->toQuery());
    }
}
