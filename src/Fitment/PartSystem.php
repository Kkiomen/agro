<?php

declare(strict_types=1);

namespace App\Fitment;

/** Uklad maszyny - drugi krok doboru ("czego dotyczy naprawa?"). */
enum PartSystem: string
{
    case Cooling = 'chlodzenie';
    case Filters = 'filtry';
    case Starting = 'rozruch';
    case Brakes = 'hamulce';
    case Clutch = 'sprzeglo';
    case Hydraulics = 'hydraulika';
    case Drive = 'naped';
    case Work = 'elementy-robocze';

    public function label(): string
    {
        return match ($this) {
            self::Cooling => 'Układ chłodzenia',
            self::Filters => 'Filtry',
            self::Starting => 'Rozruch i elektryka',
            self::Brakes => 'Hamulce',
            self::Clutch => 'Sprzęgło',
            self::Hydraulics => 'Hydraulika',
            self::Drive => 'Napęd i łożyska',
            self::Work => 'Elementy robocze',
        };
    }

    public function hint(): string
    {
        return match ($this) {
            self::Cooling => 'przewody, pompa wody, chłodnica',
            self::Filters => 'oleju, paliwa, powietrza',
            self::Starting => 'rozrusznik, alternator, akumulator',
            self::Brakes => 'szczęki, tarcze',
            self::Clutch => 'tarcze sprzęgłowe',
            self::Hydraulics => 'pompy, siłowniki, węże',
            self::Drive => 'łożyska, paski, uszczelniacze',
            self::Work => 'noże, zęby',
        };
    }

    public function icon(): string
    {
        return match ($this) {
            self::Cooling => 'tabler:temperature',
            self::Filters => 'tabler:filter',
            self::Starting => 'tabler:bolt',
            self::Brakes => 'tabler:disc',
            self::Clutch => 'tabler:circle-dot',
            self::Hydraulics => 'tabler:droplet',
            self::Drive => 'tabler:settings',
            self::Work => 'tabler:shovel',
        };
    }
}
