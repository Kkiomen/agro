<?php

declare(strict_types=1);

namespace App\Tests\Unit;

use App\Entity\Fitment\MachineVariant;
use App\Shop\PartQuery;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;

final class PartQueryTest extends TestCase
{
    /** @param list<string> $slugs */
    #[DataProvider('machines')]
    public function testRecognisesMachine(string $text, array $slugs, int $terms): void
    {
        $query = PartQuery::parse($text, self::variants());

        self::assertSame($slugs, array_map(static fn (MachineVariant $v): string => $v->getSlug(), $query->variants));
        self::assertCount($terms, $query->terms);
    }

    /** @return iterable<string, array{string, list<string>, int}> */
    public static function machines(): iterable
    {
        yield 'potocznie, dwa silniki' => ['rurka od chłodzenia C-360', ['c360', 'c3603p'], 2];
        yield 'dokladna wersja' => ['pompa wody c 360 3p', ['c3603p'], 2];
        yield 'marka nie jest szukanym slowem' => ['Ursus C360 filtr', ['c360', 'c3603p'], 1];
        yield 'marka z modelem jako alias' => ['filtr MTZ 80', ['mtz'], 1];
        yield 'dluzszy numer to inna maszyna' => ['filtr MTZ-800', [], 2];
        yield 'sama maszyna' => ['mtz-80', ['mtz'], 0];
        yield 'numer czesci' => ['6206-2RS', [], 1];
    }

    public function testEverydayNamesBecomeCatalogueNames(): void
    {
        $terms = PartQuery::parse('rurka od chlodzenia', [])->terms;

        self::assertContains('przewód', $terms[0]);
        self::assertContains('chłodni', $terms[1]);
    }

    public function testInflectedWordIsShortened(): void
    {
        self::assertSame([['filtr'], ['tarcz']], PartQuery::parse('filtry tarcza', [])->terms);
    }

    public function testShortSynonymDoesNotCaptureLongerWord(): void
    {
        self::assertNotContains('wał', PartQuery::parse('walcarka', [])->terms[0]);
        self::assertSame([['wał']], PartQuery::parse('wałek', [])->terms);
    }

    /** @return list<MachineVariant> */
    private static function variants(): array
    {
        $variants = [];
        foreach ([['Ursus', 'c360', 'C-360, C360, 360'], ['Ursus', 'c3603p', 'C-360-3P, C-360, C360, 360'], ['MTZ', 'mtz', 'MTZ-80, MTZ-82']] as [$brand, $slug, $aliases]) {
            $variant = new MachineVariant($brand, 'x', 'x', $slug, null);
            $variant->setAliases($aliases);
            $variants[] = $variant;
        }

        return $variants;
    }
}
