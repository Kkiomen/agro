<?php

declare(strict_types=1);

namespace App\Shop;

/** Dni robocze w Polsce (bez weekendow i swiat ustawowych). */
final class WorkingDays
{
    public static function isWorkingDay(\DateTimeImmutable $day): bool
    {
        if ((int) $day->format('N') >= 6) {
            return false;
        }

        return !in_array($day->format('m-d'), self::holidays((int) $day->format('Y')), true);
    }

    /** Najblizszy dzien roboczy >= $day. */
    public static function nextWorkingDay(\DateTimeImmutable $day): \DateTimeImmutable
    {
        while (!self::isWorkingDay($day)) {
            $day = $day->modify('+1 day');
        }

        return $day;
    }

    public static function addWorkingDays(\DateTimeImmutable $day, int $days): \DateTimeImmutable
    {
        $day = self::nextWorkingDay($day);
        for ($i = 0; $i < $days; ++$i) {
            $day = self::nextWorkingDay($day->modify('+1 day'));
        }

        return $day;
    }

    /** @return list<string> daty "m-d" swiat w danym roku */
    private static function holidays(int $year): array
    {
        $easter = self::easterSunday($year);
        $fixed = ['01-01', '01-06', '05-01', '05-03', '08-15', '11-01', '11-11', '12-25', '12-26'];
        if ($year >= 2025) {
            $fixed[] = '12-24'; // Wigilia wolna od 2025 r.
        }

        return array_merge($fixed, [
            $easter->modify('+1 day')->format('m-d'),   // Poniedzialek Wielkanocny
            $easter->modify('+49 days')->format('m-d'), // Zeslanie Ducha Swietego (niedziela)
            $easter->modify('+60 days')->format('m-d'), // Boze Cialo
        ]);
    }

    /** Algorytm Meeusa/Jonesa/Butchera. */
    private static function easterSunday(int $year): \DateTimeImmutable
    {
        $a = $year % 19; $b = intdiv($year, 100); $c = $year % 100;
        $d = intdiv($b, 4); $e = $b % 4; $f = intdiv($b + 8, 25); $g = intdiv($b - $f + 1, 3);
        $h = (19 * $a + $b - $d - $g + 15) % 30; $i = intdiv($c, 4); $k = $c % 4;
        $l = (32 + 2 * $e + 2 * $i - $h - $k) % 7; $m = intdiv($a + 11 * $h + 22 * $l, 451);
        $month = intdiv($h + $l - 7 * $m + 114, 31); $day = (($h + $l - 7 * $m + 114) % 31) + 1;

        return new \DateTimeImmutable(sprintf('%04d-%02d-%02d', $year, $month, $day));
    }
}
