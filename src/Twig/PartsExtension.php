<?php

declare(strict_types=1);

namespace App\Twig;

use App\Entity\Product\PartNumber;
use App\Entity\Product\Product;
use App\Shop\Availability;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

/** Zamienniki, numery czesci i dostepnosc (magazyn + dostawca) w szablonach sklepu. */
final class PartsExtension extends AbstractExtension
{
    private const QUALITY_ORDER = [Product::QUALITY_ORIGINAL => 0, Product::QUALITY_PREMIUM => 1, Product::QUALITY_REGENERATED => 2, Product::QUALITY_ECONOMY => 3];

    /** @var array<int, list<Product>> */
    private array $alternativesCache = [];

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly ChannelContextInterface $channelContext,
        private readonly Availability $availability,
        private readonly \Sylius\Component\Core\Calculator\ProductVariantPricesCalculatorInterface $pricesCalculator,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('agrosello_alternatives', $this->alternatives(...)),
            new TwigFunction('agrosello_related', $this->related(...)),
            new TwigFunction('agrosello_part_numbers', $this->partNumbers(...)),
            new TwigFunction('agrosello_availability', $this->availability->of(...)),
            new TwigFunction('agrosello_cutoff_remaining', $this->availability->cutoffRemaining(...)),
            new TwigFunction('agrosello_cutoff_time', $this->availability->cutoffTime(...)),
            new TwigFunction('agrosello_quality_labels', static fn (): array => Product::QUALITIES),
            new TwigFunction('agrosello_kit_total', $this->kitTotal(...)),
            new TwigFunction('agrosello_product_questions', fn (Product $product): array => $this->entityManager->getRepository(\App\Entity\Shop\ProductQuestion::class)->findBy(['product' => $product, 'published' => true], ['answeredAt' => 'DESC'], 20)),
        ];
    }

    /**
     * Inne produkty z tej samej grupy zamiennosci (wlacznie z tym produktem, gdy $includeSelf).
     *
     * @return list<Product>
     */
    public function alternatives(Product $product, bool $includeSelf = false): array
    {
        $group = $product->getInterchangeGroup();
        if (null === $group) {
            return [];
        }

        if (!isset($this->alternativesCache[$product->getId()])) {
            /** @var list<Product> $found */
            $found = $this->entityManager->createQueryBuilder()
                ->select('p')
                ->from(Product::class, 'p')
                ->where('p.interchangeGroup = :group')
                ->andWhere('p.enabled = true')
                ->andWhere(':channel MEMBER OF p.channels')
                ->setParameter('group', $group)
                ->setParameter('channel', $this->channelContext->getChannel())
                ->getQuery()
                ->getResult();

            usort($found, static fn (Product $a, Product $b): int => (self::QUALITY_ORDER[$a->getPartQuality() ?? ''] ?? 9) <=> (self::QUALITY_ORDER[$b->getPartQuality() ?? ''] ?? 9));
            $this->alternativesCache[$product->getId()] = $found;
        }

        $all = $this->alternativesCache[$product->getId()];
        if ($includeSelf) {
            return count($all) > 1 ? $all : [];
        }

        return array_values(array_filter($all, static fn (Product $p): bool => $p !== $product));
    }

    /**
     * Powiazane czesci pod karta produktu: najpierw do tych samych maszyn (atrybut "pasuje_do"),
     * potem z tej samej kategorii. Bez samego produktu i bez jego zamiennikow (sa w tabeli wyzej).
     *
     * @return array{label: string, products: list<Product>}
     */
    public function related(Product $product, int $limit = 4): array
    {
        $exclude = array_map(static fn (Product $p): int => (int) $p->getId(), $this->alternatives($product, true));
        $exclude[] = (int) $product->getId();
        $channel = $this->channelContext->getChannel();
        $base = fn () => $this->entityManager->createQueryBuilder()
            ->select('p')->from(Product::class, 'p')
            ->where('p.enabled = true')
            ->andWhere(':channel MEMBER OF p.channels')
            ->andWhere('p.id NOT IN (:exclude)')
            ->setParameter('channel', $channel)
            ->setParameter('exclude', $exclude)
            ->setMaxResults($limit * 2);

        $fits = null;
        foreach ($product->getAttributes() as $value) {
            if ('pasuje_do' === $value->getAttribute()?->getCode() && is_string($value->getValue())) {
                $fits = $value->getValue();
                break;
            }
        }
        $tokens = array_slice(array_values(array_filter(array_map('trim', explode(',', (string) $fits)), static fn (string $t): bool => mb_strlen($t) >= 3)), 0, 5);

        $byMachine = [];
        if ([] !== $tokens) {
            $qb = $base()->join('p.attributes', 'av')->join('av.attribute', 'a')->andWhere('a.code = :fitsCode')->setParameter('fitsCode', 'pasuje_do');
            $or = $qb->expr()->orX();
            foreach ($tokens as $i => $token) {
                $or->add($qb->expr()->like('av.text', ':t' . $i));
                $qb->setParameter('t' . $i, '%' . addcslashes($token, '%_') . '%');
            }
            $byMachine = $qb->andWhere($or)->getQuery()->getResult();
        }

        $byTaxon = [];
        if (null !== $product->getMainTaxon() && count($byMachine) < $limit) {
            $byTaxon = $base()->andWhere('p.mainTaxon = :taxon')->setParameter('taxon', $product->getMainTaxon())->getQuery()->getResult();
        }

        $unique = [];
        foreach ([...$byMachine, ...$byTaxon] as $p) {
            $unique[$p->getId()] ??= $p;
        }

        return [
            'label' => [] !== $byMachine ? 'Inne części do tych maszyn' : 'Z tej samej kategorii',
            'products' => array_slice(array_values($unique), 0, $limit),
        ];
    }

    /**
     * Numery pogrupowane wg typu, w kolejnosci: OEM, producent, zamiennik, stary.
     *
     * @return array<string, list<PartNumber>>
     */
    public function partNumbers(Product $product): array
    {
        $groups = [];
        foreach ([PartNumber::TYPE_OEM, PartNumber::TYPE_MANUFACTURER, PartNumber::TYPE_REPLACEMENT, PartNumber::TYPE_OLD] as $type) {
            $numbers = $product->getPartNumbers()->filter(static fn (PartNumber $n): bool => $n->getType() === $type)->getValues();
            if ([] !== $numbers) {
                $groups[PartNumber::LABELS[$type]] = $numbers;
            }
        }

        return $groups;
    }

    /** @return array{regular: int, final: int, missing: bool} */
    public function kitTotal(\App\Entity\Shop\ServiceKit $kit): array
    {
        $channel = $this->channelContext->getChannel();
        $regular = 0;
        $missing = false;
        foreach ($kit->getItems() as $item) {
            $variant = $item->getProduct()->getEnabledVariants()->first();
            if (!$variant instanceof ProductVariantInterface || !$item->getProduct()->isEnabled()) {
                $missing = true;
                continue;
            }
            $regular += $this->pricesCalculator->calculate($variant, ['channel' => $channel]) * $item->getQuantity();
            $missing = $missing || !$this->availability->of($variant)['orderable'];
        }

        return ['regular' => $regular, 'final' => (int) round($regular * (1 - $kit->getDiscountPercent() / 100)), 'missing' => $missing];
    }
}
