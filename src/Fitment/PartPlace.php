<?php

declare(strict_types=1);

namespace App\Fitment;

/** Rodzaj czesci i jej miejsce w ukladzie - trzeci krok doboru ("gorny czy dolny?"). */
enum PartPlace: string
{
    case HoseUpper = 'przewod-gorny';
    case HoseLower = 'przewod-dolny';
    case HoseThermostat = 'przewod-termostatu';
    case HoseSet = 'komplet-przewodow';
    case WaterPump = 'pompa-wody';
    case Radiator = 'chlodnica';
    case Thermostat = 'termostat';
    case FanBelt = 'pasek-wentylatora';
    case OilFilter = 'filtr-oleju';
    case FuelFilter = 'filtr-paliwa';
    case AirFilter = 'filtr-powietrza';
    case Starter = 'rozrusznik';
    case Alternator = 'alternator';
    case Battery = 'akumulator';
    case Light = 'oswietlenie';
    case BrakeShoe = 'szczeki-hamulcowe';
    case BrakeDisc = 'tarcza-hamulcowa';
    case ClutchDisc = 'tarcza-sprzegla';
    case HydraulicPump = 'pompa-hydrauliczna';
    case Cylinder = 'silownik';
    case HydraulicHose = 'waz-hydrauliczny';
    case Coupling = 'szybkozlacze';
    case HydraulicOil = 'olej';
    case Bearing = 'lozysko';
    case Seal = 'uszczelniacz';
    case Belt = 'pasek';
    case Shaft = 'wal';
    case Blade = 'noz';
    case Tine = 'zab';

    public function label(): string
    {
        return match ($this) {
            self::HoseUpper => 'Przewód chłodnicy górny',
            self::HoseLower => 'Przewód chłodnicy dolny',
            self::HoseThermostat => 'Przewód termostatu',
            self::HoseSet => 'Komplet przewodów',
            self::WaterPump => 'Pompa wody',
            self::Radiator => 'Chłodnica',
            self::Thermostat => 'Termostat',
            self::FanBelt => 'Pasek wentylatora',
            self::OilFilter => 'Filtr oleju',
            self::FuelFilter => 'Filtr paliwa',
            self::AirFilter => 'Filtr powietrza',
            self::Starter => 'Rozrusznik',
            self::Alternator => 'Alternator',
            self::Battery => 'Akumulator',
            self::Light => 'Oświetlenie',
            self::BrakeShoe => 'Szczęki hamulcowe',
            self::BrakeDisc => 'Tarcza hamulcowa',
            self::ClutchDisc => 'Tarcza sprzęgła',
            self::HydraulicPump => 'Pompa hydrauliczna',
            self::Cylinder => 'Siłownik',
            self::HydraulicHose => 'Wąż hydrauliczny',
            self::Coupling => 'Szybkozłącze',
            self::HydraulicOil => 'Olej hydrauliczny',
            self::Bearing => 'Łożysko',
            self::Seal => 'Uszczelniacz',
            self::Belt => 'Pasek klinowy',
            self::Shaft => 'Wał przegubowy',
            self::Blade => 'Nóż',
            self::Tine => 'Ząb sprężynowy',
        };
    }

    public function system(): PartSystem
    {
        return match ($this) {
            self::HoseUpper, self::HoseLower, self::HoseThermostat, self::HoseSet, self::WaterPump,
            self::Radiator, self::Thermostat, self::FanBelt => PartSystem::Cooling,
            self::OilFilter, self::FuelFilter, self::AirFilter => PartSystem::Filters,
            self::Starter, self::Alternator, self::Battery, self::Light => PartSystem::Starting,
            self::BrakeShoe, self::BrakeDisc => PartSystem::Brakes,
            self::ClutchDisc => PartSystem::Clutch,
            self::HydraulicPump, self::Cylinder, self::HydraulicHose, self::Coupling, self::HydraulicOil => PartSystem::Hydraulics,
            self::Bearing, self::Seal, self::Belt, self::Shaft => PartSystem::Drive,
            self::Blade, self::Tine => PartSystem::Work,
        };
    }
}
