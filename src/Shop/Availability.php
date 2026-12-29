<?php

declare(strict_types=1);

namespace App\Shop;

use App\Entity\Product\ProductVariant;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Symfony\Component\DependencyInjection\Attribute\Autowire;

/**
 * Dostepnosc czesci dla klienta: nasz magazyn -> wysylka dzis/jutro, dostawca -> wysylka za N dni roboczych.
 */
final class Availability
{
    public const LOW_STOCK = 5;

    public function __construct(
        #[Autowire('%app.shipping_cutoff%')]
        private readonly string $cutoff = '14:00',
        #[Autowire('%app.timezone%')]
        private readonly string $timezone = 'Europe/Warsaw',
    ) {
    }

    /**
     * @return array{status: string, label: string, detail: ?string, dispatch: ?\DateTimeImmutable, own: int, supplier: ?int, orderable: bool}
     */
    public function of(?ProductVariantInterface $variant, ?\DateTimeImmutable $now = null): array
    {
        $now ??= new \DateTimeImmutable('now', new \DateTimeZone($this->timezone));

        if (null === $variant) {
            return $this->result('out_of_stock', 'Niedostępny', null, null, 0, null, false);
        }

        if (!$variant->isTracked()) {
            return $this->result('in_stock', 'Dostępny', $this->dispatchText($this->ownDispatch($now), $now), $this->ownDispatch($now), PHP_INT_MAX, null, true);
        }

        $own = max(0, $variant->getOnHand() - $variant->getOnHold());
        $supplier = $variant instanceof ProductVariant ? $variant->getSupplierOnHand() : null;

        if ($own > 0) {
            $dispatch = $this->ownDispatch($now);

            return $this->result($own <= self::LOW_STOCK ? 'low_stock' : 'in_stock', $own <= self::LOW_STOCK ? sprintf('Ostatnie %d szt.', $own) : 'Dostępny od ręki', $this->dispatchText($dispatch, $now), $dispatch, $own, $supplier, true);
        }

        if (null !== $supplier && $supplier > 0) {
            $lead = $variant instanceof ProductVariant ? ($variant->getSupplierLeadDays() ?? 3) : 3;
            $dispatch = WorkingDays::addWorkingDays($this->ownDispatch($now), max(1, $lead));

            return $this->result('supplier', sprintf('U dostawcy – %d %s', $lead, 1 === $lead ? 'dzień' : 'dni robocze'), 'Wysyłka ' . $this->dayText($dispatch, $now), $dispatch, 0, $supplier, true);
        }

        return $this->result('out_of_stock', 'Chwilowo brak', 'Zapytaj o termin lub ustaw powiadomienie', null, 0, $supplier, false);
    }

    /** Ile czasu do godziny granicznej wysylki dzisiaj (null, gdy dzis juz nie wyslemy). */
    public function cutoffRemaining(?\DateTimeImmutable $now = null): ?\DateInterval
    {
        $now ??= new \DateTimeImmutable('now', new \DateTimeZone($this->timezone));
        $cutoff = $this->cutoffToday($now);

        return WorkingDays::isWorkingDay($now) && $now < $cutoff ? $now->diff($cutoff) : null;
    }

    public function cutoffTime(): string
    {
        return $this->cutoff;
    }

    private function ownDispatch(\DateTimeImmutable $now): \DateTimeImmutable
    {
        $today = $now->setTime(0, 0);
        if (WorkingDays::isWorkingDay($now) && $now < $this->cutoffToday($now)) {
            return $today;
        }

        return WorkingDays::nextWorkingDay($today->modify('+1 day'));
    }

    private function cutoffToday(\DateTimeImmutable $now): \DateTimeImmutable
    {
        [$hour, $minute] = array_map('intval', explode(':', $this->cutoff) + [1 => 0]);

        return $now->setTime($hour, $minute);
    }

    private function dispatchText(\DateTimeImmutable $dispatch, \DateTimeImmutable $now): string
    {
        return 'Wysyłka ' . $this->dayText($dispatch, $now);
    }

    private function dayText(\DateTimeImmutable $day, \DateTimeImmutable $now): string
    {
        $diff = (int) $now->setTime(0, 0)->diff($day->setTime(0, 0))->format('%r%a');
        $days = ['', 'w poniedziałek', 'we wtorek', 'w środę', 'w czwartek', 'w piątek', 'w sobotę', 'w niedzielę'];

        return match (true) {
            $diff <= 0 => 'dziś',
            1 === $diff => 'jutro',
            $diff < 7 => $days[(int) $day->format('N')] . ' (' . $day->format('d.m') . ')',
            default => $day->format('d.m.Y'),
        };
    }

    /** @return array{status: string, label: string, detail: ?string, dispatch: ?\DateTimeImmutable, own: int, supplier: ?int, orderable: bool} */
    private function result(string $status, string $label, ?string $detail, ?\DateTimeImmutable $dispatch, int $own, ?int $supplier, bool $orderable): array
    {
        return compact('status', 'label', 'detail', 'dispatch', 'own', 'supplier', 'orderable');
    }
}
