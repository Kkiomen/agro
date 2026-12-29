<?php

declare(strict_types=1);

namespace App\Shop;

use App\Entity\Fitment\MachineVariant;

/**
 * Rozumie zapytanie klienta: wyciaga maszyne ("C-360", "mtz 80"), odrzuca slowa bez znaczenia ("od", "do")
 * i zamienia potoczne nazwy na te z oferty ("rurka" = przewod/waz, "chlodzenia" = chlodnicy/chlodzenia).
 */
final readonly class PartQuery
{
    private const STOP_WORDS = ['od', 'do', 'z', 'ze', 'na', 'w', 'i', 'dla', 'przy', 'czesc', 'czesci', 'ciagnik', 'ciagnika', 'traktor', 'traktora'];

    /** Poczatek slowa (bez polskich znakow) => fragmenty szukane w ofercie. */
    private const SYNONYMS = [
        'rurk' => ['przewód', 'przewod', 'wąż'], 'rura' => ['przewód', 'przewod', 'wąż'], 'rury' => ['przewód', 'przewod', 'wąż'],
        'waz' => ['wąż', 'węż', 'przewód', 'przewod'], 'wez' => ['wąż', 'węż', 'przewód', 'przewod'], 'szlauch' => ['przewód', 'przewod', 'wąż'],
        'przewod' => ['przewód', 'przewod', 'wąż'],
        'chlodz' => ['chłodz', 'chłodni'], 'chlodnic' => ['chłodnic'],
        'wod' => ['wod'], 'pomp' => ['pomp'], 'lozysk' => ['łożysk'],
        'uszczelniacz' => ['uszczelniacz', 'simmering'], 'simering' => ['simmering'], 'simmering' => ['simmering', 'uszczelniacz'],
        'pask' => ['pasek'], 'pasek' => ['pasek'], 'sprzegl' => ['sprzęg'],
        'hamul' => ['hamul'], 'okladzin' => ['hamul', 'okładzin'], 'klock' => ['hamul'],
        'pradnic' => ['alternator', 'prądnic'], 'ladowani' => ['alternator'], 'bateri' => ['akumulator'],
        'silownik' => ['siłownik'], 'walek' => ['wał'], 'wal' => ['wał'],
        'gorn' => ['górn'], 'doln' => ['doln'], 'ciegl' => ['cięgł'],
    ];

    /**
     * @param list<MachineVariant> $variants maszyny rozpoznane w zapytaniu
     * @param list<list<string>>   $terms    kazdy element musi pasowac; w elemencie wystarczy jeden wariant
     */
    private function __construct(public string $text, public array $variants, public array $terms)
    {
    }

    /** @param list<MachineVariant> $variants */
    public static function parse(string $text, array $variants): self
    {
        $tokens = preg_split('/[\s,;]+/u', trim($text), -1, \PREG_SPLIT_NO_EMPTY) ?: [];
        [$found, $rest] = self::extractMachine($tokens, $variants);

        $terms = [];
        foreach ($rest as $token) {
            $alternatives = self::alternatives($token);
            if ([] !== $alternatives) {
                $terms[] = $alternatives;
            }
        }

        return new self(trim($text), $found, $terms);
    }

    public function forMachine(MachineVariant $variant): self
    {
        return new self($this->text, [$variant], $this->terms);
    }

    public static function fold(string $text): string
    {
        return strtr(mb_strtolower($text), ['ą' => 'a', 'ć' => 'c', 'ę' => 'e', 'ł' => 'l', 'ń' => 'n', 'ó' => 'o', 'ś' => 's', 'ź' => 'z', 'ż' => 'z']);
    }

    /**
     * Najdluzszy zapis wygrywa, zeby "C-360 3P" nie zostalo wziete za "C-360".
     * Porownujemy cale slowa: "MTZ-800" nie jest "MTZ-80".
     *
     * @param list<string>         $tokens
     * @param list<MachineVariant> $variants
     *
     * @return array{0: list<MachineVariant>, 1: list<string>}
     */
    private static function extractMachine(array $tokens, array $variants): array
    {
        $byAlias = [];
        foreach ($variants as $variant) {
            foreach ($variant->getAliasList() as $alias) {
                $byAlias[self::key($alias)][$variant->getSlug()] = $variant;
            }
        }

        for ($length = min(3, count($tokens)); $length >= 1; --$length) {
            for ($start = 0; $start + $length <= count($tokens); ++$start) {
                $key = self::key(implode('', array_slice($tokens, $start, $length)));
                if (!isset($byAlias[$key])) {
                    continue;
                }
                $found = array_values($byAlias[$key]);
                array_splice($tokens, $start, $length);
                $brands = [];
                foreach ($found as $variant) {
                    foreach (explode(' ', self::fold($variant->getBrand())) as $word) {
                        $brands[] = $word;
                    }
                }

                return [$found, array_values(array_filter($tokens, static fn (string $t): bool => !in_array(self::fold($t), $brands, true)))];
            }
        }

        return [[], $tokens];
    }

    private static function key(string $text): string
    {
        return (string) preg_replace('/[^a-z0-9]+/', '', self::fold($text));
    }

    /** @return list<string> */
    private static function alternatives(string $token): array
    {
        $folded = self::fold(trim($token, '.!?"\'()'));
        if ('' === $folded || in_array($folded, self::STOP_WORDS, true)) {
            return [];
        }

        $best = '';
        foreach (array_keys(self::SYNONYMS) as $prefix) {
            if (str_starts_with($folded, $prefix) && strlen($prefix) > strlen($best)) {
                $best = $prefix;
            }
        }
        // Krotkie poczatki ("wal", "waz") tylko dla krotkich slow, inaczej "walcarka" stalaby sie walem.
        if ('' !== $best && (strlen($best) > 3 || strlen($folded) <= 5)) {
            return self::SYNONYMS[$best];
        }

        // Odcinamy koncowke odmiany: "filtry" -> "filtr", "tarcza" -> "tarcz".
        $word = mb_strtolower(trim($token, '.!?"\'()'));
        if (mb_strlen($word) >= 5 && 1 === preg_match('/^\p{L}+$/u', $word)) {
            $word = (string) preg_replace('/(?:ami|ach|ow|ów|em|a|e|i|o|u|y|ą|ę)$/u', '', $word);
        }

        return [$word];
    }
}
