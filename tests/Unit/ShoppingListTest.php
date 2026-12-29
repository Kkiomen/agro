<?php

declare(strict_types=1);

namespace App\Tests\Unit;

use App\Entity\Customer\Customer;
use App\Entity\Shop\ShoppingList;
use PHPUnit\Framework\TestCase;

final class ShoppingListTest extends TestCase
{
    public function testNameIsBuiltFromClientAndVehicle(): void
    {
        self::assertSame('Nowak – MTZ 82', ShoppingList::nameFor(' Nowak ', 'MTZ 82', 'Moja lista'));
        self::assertSame('MTZ 82', ShoppingList::nameFor('', 'MTZ 82', 'Moja lista'));
        self::assertSame('Moja lista', ShoppingList::nameFor(' ', null, 'Moja lista'));
        self::assertSame(120, mb_strlen(ShoppingList::nameFor(str_repeat('ż', 100), str_repeat('ó', 100), 'x')));
    }

    public function testBlankClientMeansOwnList(): void
    {
        $list = new ShoppingList(new Customer(), 'Przegląd');
        $list->assignTo('Nowak', 'MTZ 82');
        self::assertSame(['Nowak', 'MTZ 82'], [$list->getClientName(), $list->getVehicle()]);

        $list->assignTo('  ', '');
        self::assertSame([null, null], [$list->getClientName(), $list->getVehicle()]);
    }
}
