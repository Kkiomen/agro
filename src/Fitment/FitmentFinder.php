<?php

declare(strict_types=1);

namespace App\Fitment;

use App\Entity\Fitment\Fitment;
use App\Entity\Fitment\MachineVariant;
use App\Entity\Fitment\SimilarPart;
use App\Entity\Product\Product;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Contracts\Service\ResetInterface;

/** Dobor czesci do maszyny na podstawie powiazan potwierdzonych przez specjaliste. */
final class FitmentFinder implements ResetInterface
{
    /** @var array<int, list<Fitment>>|null */
    private ?array $byProduct = null;

    public function __construct(private readonly EntityManagerInterface $entityManager)
    {
    }

    public function reset(): void
    {
        $this->byProduct = null;
    }

    /** @return list<MachineVariant> */
    public function variants(): array
    {
        return $this->entityManager->createQueryBuilder()
            ->select('v', 'e')->from(MachineVariant::class, 'v')->leftJoin('v.engine', 'e')
            ->orderBy('v.position', 'ASC')->addOrderBy('v.id', 'ASC')
            ->getQuery()->getResult();
    }

    /**
     * Drzewo do wyboru maszyny: marka => model => warianty (wiecej niz jeden = pytamy o silnik).
     *
     * @return array<string, array<string, list<MachineVariant>>>
     */
    public function tree(): array
    {
        $tree = [];
        foreach ($this->variants() as $variant) {
            $tree[$variant->getBrand()][$variant->getModel()][] = $variant;
        }

        return $tree;
    }

    /** @return list<Fitment> */
    public function fitmentsOf(Product $product): array
    {
        if (null === $this->byProduct) {
            // Jedno zapytanie na zadanie: listy produktow pytaja o kazda karte osobno.
            $this->byProduct = [];
            $all = $this->entityManager->createQueryBuilder()
                ->select('f', 'v', 'e')->from(Fitment::class, 'f')
                ->leftJoin('f.variant', 'v')->leftJoin('f.engine', 'e')
                ->orderBy('v.position', 'ASC')->addOrderBy('f.id', 'ASC')
                ->getQuery()->getResult();
            foreach ($all as $fitment) {
                $this->byProduct[(int) $fitment->getProduct()->getId()][] = $fitment;
            }
        }

        return $this->byProduct[(int) $product->getId()] ?? [];
    }

    /** @return list<Fitment> */
    public function confirmedOf(Product $product): array
    {
        return array_values(array_filter($this->fitmentsOf($product), static fn (Fitment $f): bool => Fitment::STATUS_CONFIRMED === $f->getStatus()));
    }

    /** Null, gdy o czesci nie wiadomo nic (np. rekawice) - wtedy sklep nie pokazuje zadnego komunikatu. */
    public function check(Product $product, ?MachineVariant $variant, ?int $year = null): ?FitResult
    {
        return self::evaluate($this->fitmentsOf($product), $variant, $year);
    }

    /**
     * Decyzja o konkretnej maszynie jest wazniejsza niz o silniku, a ta wazniejsza niz "uniwersalna".
     *
     * @param list<Fitment> $fitments
     */
    public static function evaluate(array $fitments, ?MachineVariant $variant, ?int $year = null): ?FitResult
    {
        if ([] === $fitments) {
            return null;
        }

        $levels = [[], [], []];
        foreach ($fitments as $fitment) {
            if (Fitment::STATUS_PROPOSED === $fitment->getStatus()) {
                continue;
            }
            if ($fitment->isUniversal()) {
                $levels[2][] = $fitment;
            } elseif (null !== $variant && $fitment->covers($variant)) {
                $levels[null !== $fitment->getVariant() ? 0 : 1][] = $fitment;
            }
        }

        foreach ($levels as $level => $decisions) {
            $yearNeeded = null;
            $outsideYears = null;
            foreach ($decisions as $fitment) {
                if (Fitment::STATUS_REJECTED === $fitment->getStatus()) {
                    return new FitResult(FitResult::NOT, $fitment);
                }
            }
            foreach ($decisions as $fitment) {
                if (2 === $level) {
                    return new FitResult(FitResult::UNIVERSAL, $fitment);
                }
                if (!$fitment->hasYearLimit() || (null !== $year && $fitment->coversYear($year))) {
                    return new FitResult(FitResult::FITS, $fitment);
                }
                null === $year ? $yearNeeded ??= $fitment : $outsideYears ??= $fitment;
            }
            if (null !== $yearNeeded) {
                return new FitResult(FitResult::YEAR_NEEDED, $yearNeeded);
            }
            if (null !== $outsideYears) {
                return new FitResult(FitResult::NOT, $outsideYears);
            }
        }

        return new FitResult(FitResult::UNCONFIRMED);
    }

    /**
     * Czesci do maszyny pogrupowane: uklad => miejsce => powiazania. Bez czesci uniwersalnych.
     *
     * @return array<string, array<string, list<Fitment>>>
     */
    public function partsFor(MachineVariant $variant, ?int $year = null): array
    {
        $found = [];
        foreach ($this->enabledProducts() as $product) {
            $result = $this->check($product, $variant, $year);
            if (null !== $result?->fitment && in_array($result->state, [FitResult::FITS, FitResult::YEAR_NEEDED], true)) {
                $place = $result->fitment->getPlace();
                $found[$place->system()->value][$place->value][] = $result->fitment;
            }
        }

        // Kolejnosc jak w enumach, zeby przewod gorny zawsze byl przed dolnym.
        $sorted = [];
        foreach (PartPlace::cases() as $place) {
            $items = $found[$place->system()->value][$place->value] ?? null;
            if (null !== $items) {
                $sorted[$place->system()->value][$place->value] = $items;
            }
        }

        return $sorted;
    }

    /** @return list<Product> */
    public function productsFor(MachineVariant $variant, ?int $year = null): array
    {
        $products = [];
        foreach ($this->partsFor($variant, $year) as $places) {
            foreach ($places as $fitments) {
                foreach ($fitments as $fitment) {
                    $products[] = $fitment->getProduct();
                }
            }
        }

        return $products;
    }

    /**
     * Maszyny, o ktorych wiadomo, ze czesc do nich pasuje albo nie pasuje. Bez czesci uniwersalnych.
     *
     * @return list<array{variant: MachineVariant, fit: FitResult}>
     */
    public function machinesFor(Product $product): array
    {
        $machines = [];
        foreach ($this->variants() as $variant) {
            $fit = $this->check($product, $variant);
            if (null !== $fit?->fitment && FitResult::UNIVERSAL !== $fit->state) {
                $machines[] = ['variant' => $variant, 'fit' => $fit];
            }
        }

        return $machines;
    }

    /** @return list<SimilarPart> */
    public function similarTo(Product $product): array
    {
        return array_values(array_filter(
            $this->entityManager->getRepository(SimilarPart::class)->findBy(['product' => $product], ['id' => 'ASC']),
            static fn (SimilarPart $s): bool => $s->getSimilar()->isEnabled(),
        ));
    }

    /** @return list<Product> */
    private function enabledProducts(): array
    {
        return $this->entityManager->createQueryBuilder()
            ->select('p', 't')->from(Product::class, 'p')->leftJoin('p.translations', 't')
            ->where('p.enabled = true')
            ->andWhere(sprintf('EXISTS (SELECT 1 FROM %s f WHERE f.product = p)', Fitment::class))
            ->orderBy('p.id', 'ASC')
            ->getQuery()->getResult();
    }
}
