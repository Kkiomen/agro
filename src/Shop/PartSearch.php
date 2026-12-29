<?php

declare(strict_types=1);

namespace App\Shop;

use App\Entity\Fitment\MachineVariant;
use App\Entity\Product\PartNumber;
use App\Entity\Product\Product;
use App\Entity\Product\ProductAttributeValue;
use App\Fitment\FitmentFinder;
use App\Fitment\FitResult;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Locale\Context\LocaleContextInterface;

/** Wyszukiwanie czesci: nazwa, numery (takze OEM) i maszyna wpisana w zapytaniu. */
final class PartSearch
{
    private const ATTRIBUTES = ['nr_katalogowy', 'nr_oem', 'pasuje_do', 'producent'];
    private const LIMIT = 500;

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly FitmentFinder $finder,
        private readonly Garage $garage,
        private readonly ChannelContextInterface $channelContext,
        private readonly LocaleContextInterface $localeContext,
    ) {
    }

    /**
     * "universal": do maszyny nie ma czesci dedykowanych, sa tylko uniwersalne (lozyska, oleje).
     * "relaxed": nic nie pasowalo do rozpoznanej maszyny, wiec pokazujemy wyniki bez niej (i mowimy o tym klientowi).
     *
     * @param MachineVariant|null $machine maszyna wybrana na stronie; wazniejsza od tej z tekstu
     *
     * @return array{query: PartQuery, products: list<Product>, relaxed: bool, universal: bool}
     */
    public function search(string $text, ?MachineVariant $machine = null): array
    {
        $query = PartQuery::parse($text, $this->finder->variants());
        if (null !== $machine) {
            $query = $query->forMachine($machine);
        }
        $products = $this->match($query);
        $relaxed = $universal = false;

        if ([] !== $query->variants) {
            $fitting = array_values(array_filter($products, fn (Product $p): bool => $this->fitsAny($p, $query->variants)));
            if ([] === $fitting) {
                $fitting = array_values(array_filter($products, fn (Product $p): bool => FitResult::UNIVERSAL === $this->finder->check($p, $query->variants[0])?->state));
                $universal = [] !== $fitting;
            }
            $relaxed = [] === $fitting && [] !== $products;
            $products = [] === $fitting ? $products : $fitting;
        }

        // Najpierw to, co pasuje do maszyny z zapytania albo wybranej w "Moich maszynach".
        $rank = [];
        foreach ($products as $product) {
            $state = [] === $query->variants ? $this->garage->fit($product)?->state : null;
            $rank[$product->getId()] = match ($state) { FitResult::FITS => 0, FitResult::NOT => 2, default => 1 };
        }
        usort($products, static fn (Product $a, Product $b): int => $rank[$a->getId()] <=> $rank[$b->getId()] ?: strcoll((string) $a->getName(), (string) $b->getName()));

        return ['query' => $query, 'products' => $products, 'relaxed' => $relaxed, 'universal' => $universal];
    }

    /** @param list<MachineVariant> $variants */
    private function fitsAny(Product $product, array $variants): bool
    {
        foreach ($variants as $variant) {
            if (in_array($this->finder->check($product, $variant)?->state, [FitResult::FITS, FitResult::YEAR_NEEDED], true)) {
                return true;
            }
        }

        return false;
    }

    /** @return list<Product> */
    private function match(PartQuery $query): array
    {
        $qb = $this->entityManager->createQueryBuilder()
            ->select('p', 't')->from(Product::class, 'p')
            ->join('p.translations', 't', 'WITH', 't.locale = :locale')
            ->where('p.enabled = true')->andWhere(':channel MEMBER OF p.channels')
            ->setParameter('locale', $this->localeContext->getLocaleCode())
            ->setParameter('channel', $this->channelContext->getChannel())
            ->setMaxResults(self::LIMIT);

        $all = $qb->expr()->andX();
        foreach ($query->terms as $i => $alternatives) {
            $any = $qb->expr()->orX();
            foreach ($alternatives as $j => $word) {
                $name = sprintf('w%d_%d', $i, $j);
                $any->add(sprintf('t.name LIKE :%s', $name));
                $any->add(sprintf('t.shortDescription LIKE :%s', $name));
                $any->add(sprintf('p.code LIKE :%s', $name));
                $any->add(sprintf('EXISTS (SELECT 1 FROM %s av%s JOIN av%2$s.attribute at%2$s WHERE av%2$s.subject = p AND at%2$s.code IN (:codes) AND av%2$s.text LIKE :%3$s)', ProductAttributeValue::class, $name, $name));
                $qb->setParameter($name, '%' . addcslashes($word, '%_\\') . '%');
                $qb->setParameter('codes', self::ATTRIBUTES);
                $number = PartNumber::normalize($word);
                if (mb_strlen($number) >= 3) {
                    $any->add(sprintf('EXISTS (SELECT 1 FROM %s pn%s WHERE pn%2$s.product = p AND pn%2$s.normalized LIKE :n%2$s)', PartNumber::class, $name));
                    $qb->setParameter('n' . $name, '%' . $number . '%');
                }
            }
            $all->add($any);
        }

        // Numer wpisany ze spacjami ("240 1307010 A") traktujemy tez jako calosc.
        $whole = PartNumber::normalize($query->text);
        $or = $qb->expr()->orX();
        if ([] !== $query->terms) {
            $or->add($all);
        }
        if (mb_strlen($whole) >= 5 && 1 === preg_match('/\d{3}/', $whole)) {
            $or->add(sprintf('EXISTS (SELECT 1 FROM %s pw WHERE pw.product = p AND pw.normalized LIKE :whole)', PartNumber::class));
            $qb->setParameter('whole', '%' . $whole . '%');
        }
        if ($or->count() > 0) {
            $qb->andWhere($or);
        } elseif ([] === $query->variants) {
            return [];
        }

        return $qb->getQuery()->getResult();
    }
}
