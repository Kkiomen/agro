<?php

declare(strict_types=1);

namespace App\Fitment;

use App\Entity\Fitment\Fitment;

/** Odpowiedz na pytanie "czy ta czesc pasuje do mojej maszyny?". */
final readonly class FitResult
{
    public const FITS = 'fits';
    public const NOT = 'not';
    public const UNIVERSAL = 'universal';
    /** Pasuje tylko do czesci rocznikow, a rocznika nie znamy. */
    public const YEAR_NEEDED = 'year_needed';
    public const UNCONFIRMED = 'unconfirmed';

    public function __construct(public string $state, public ?Fitment $fitment = null)
    {
    }
}
