<?php

declare(strict_types=1);

namespace App\Command;

use App\Entity\Product\Product;
use App\Entity\Product\ProductVariant;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Core\Model\ChannelInterface;
use Sylius\Component\Core\Model\ChannelPricingInterface;
use Sylius\Component\Core\Model\ProductTaxonInterface;
use Sylius\Component\Core\Model\TaxonInterface;
use Sylius\Component\Product\Factory\ProductFactoryInterface;
use Sylius\Component\Taxation\Model\TaxCategoryInterface;
use Sylius\Resource\Factory\FactoryInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\String\Slugger\AsciiSlugger;

/**
 * Dane pokazowe AgroSello: zamienniki (rozne jakosci), numery czesci, wymiary, stany u dostawcy, kaucje.
 * Mozna uruchamiac wielokrotnie - istniejace produkty DEMO sa aktualizowane, brakujace tworzone.
 */
#[AsCommand(name: 'app:demo:load-extras', description: 'Wczytuje pokazowe zamienniki, numery, wymiary i stany u dostawcy dla produktow DEMO.')]
final class LoadDemoExtrasCommand extends Command
{
    private const CHANNEL = 'AGROSELLO';

    /**
     * Nowe produkty pokazowe: kod => [nazwa, cena gr, stan, glowna kategoria, opis krotki].
     */
    private const NEW_PRODUCTS = [
        'DEMO-017' => ['Pompa wodna MTZ 80/82 – zamiennik premium (DEMO)', 28900, 12, 'ciagniki_mtz', 'Zamiennik wysokiej jakości, uszczelnienie ceramiczne, 24 mies. gwarancji.'],
        'DEMO-018' => ['Pompa wodna MTZ 80/82 – zamiennik ekonomiczny (DEMO)', 21900, 0, 'ciagniki_mtz', 'Tańsza alternatywa do maszyn o mniejszym obciążeniu.'],
        'DEMO-019' => ['Rozrusznik 12V 2,8 kW regenerowany (DEMO)', 44900, 3, 'ciagniki_mtz', 'Regenerowany fabrycznie, nowe szczotki i bendiks. Kaucja zwracana po odesłaniu starego rozrusznika.'],
        'DEMO-020' => ['Łożysko kulkowe 6206 2RS – markowe (DEMO)', 3490, 40, null, 'Łożysko renomowanego producenta, smar wysokotemperaturowy.'],
        'DEMO-021' => ['Łożysko kulkowe 6205 2RS (DEMO)', 1590, 30, null, 'Łożysko jednorzędowe, uszczelnione obustronnie.'],
        'DEMO-022' => ['Łożysko kulkowe 6305 2RS (DEMO)', 2290, 18, null, 'Łożysko jednorzędowe, seria ciężka.'],
        'DEMO-023' => ['Simmering 85x110x10 (DEMO)', 1390, 20, null, 'Pierścień uszczelniający wału, guma NBR.'],
        'DEMO-024' => ['Filtr oleju silnika C-360 – zamiennik ekonomiczny (DEMO)', 1690, 60, 'filtry_oleju', 'Tańszy wkład filtra oleju do S-4003.'],
    ];

    /**
     * Dane czesci: kod => [jakosc, grupa zamiennosci, numery "numer|typ|marka", wymiary [d, D, B, L], stan u dostawcy, dni dostawy, kaucja gr].
     */
    private const PARTS = [
        'DEMO-001' => ['original', 'pompa-wody-mtz', "240-1307010-A | oem | MTZ\n240-1307010 | stary", null, 40, 2, null],
        'DEMO-017' => ['premium', 'pompa-wody-mtz', "240-1307010-A | oem | MTZ\nWP-240P | producent", null, 25, 2, null],
        'DEMO-018' => ['economy', 'pompa-wody-mtz', "240-1307010-A | oem | MTZ\nWP-240E | producent", null, 30, 3, null],
        'DEMO-002' => ['original', 'filtr-oleju-c360', "50-110-111 | oem | Ursus\nFO-360 | stary", null, 200, 1, null],
        'DEMO-024' => ['economy', 'filtr-oleju-c360', "50-110-111 | oem | Ursus\nFO-360E | producent", null, 500, 1, null],
        'DEMO-014' => ['premium', 'rozrusznik-mtz', "24.3708-01 | oem | MTZ\nST-28R | producent", null, 6, 3, null],
        'DEMO-019' => ['regenerated', 'rozrusznik-mtz', "24.3708-01 | oem | MTZ\nST-28R-REG | producent", null, 4, 5, 15000],
        'DEMO-006' => ['economy', 'lozysko-6206-2rs', "6206-2RS | producent\n6206 2RS1 | zamiennik\n180206 | stary", [30, 62, 16, null], 300, 1, null],
        'DEMO-020' => ['premium', 'lozysko-6206-2rs', "6206-2RSH | producent\n6206-2RS | zamiennik\n180206 | stary", [30, 62, 16, null], 120, 2, null],
        'DEMO-021' => ['economy', 'lozysko-6205-2rs', "6205-2RS | producent\n180205 | stary", [25, 52, 15, null], 250, 1, null],
        'DEMO-022' => ['economy', 'lozysko-6305-2rs', "6305-2RS | producent\n180305 | stary", [25, 62, 17, null], 90, 1, null],
        'DEMO-013' => ['economy', null, "85x110x12 | producent", [85, 110, 12, null], 60, 2, null],
        'DEMO-023' => ['economy', null, "85x110x10 | producent", [85, 110, 10, null], 40, 2, null],
        'DEMO-007' => ['economy', null, "17x1600 | producent\nB63 | zamiennik", [null, null, 17, 1600], 80, 1, null],
        'DEMO-004' => ['economy', null, "2SN-10-1000-M18 | producent", [10, null, null, 1000], 25, 2, null],
        'DEMO-005' => [null, null, null, null, 6, 4, null],
        'DEMO-012' => [null, null, null, null, 0, 10, null],
        'DEMO-003' => ['economy', null, "CJ-50/32-200 | producent", [50, null, null, 200], 10, 3, null],
    ];

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire(service: 'sylius.factory.product')]
        private readonly ProductFactoryInterface $productFactory,
        #[Autowire(service: 'sylius.factory.channel_pricing')]
        private readonly FactoryInterface $channelPricingFactory,
        #[Autowire(service: 'sylius.factory.product_taxon')]
        private readonly FactoryInterface $productTaxonFactory,
    ) {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $io = new SymfonyStyle($input, $output);
        $channel = $this->entityManager->getRepository(\App\Entity\Channel\Channel::class)->findOneBy(['code' => self::CHANNEL]);
        $taxCategory = $this->entityManager->getRepository(\App\Entity\Taxation\TaxCategory::class)->findOneBy(['code' => 'vat23']);
        if (!$channel instanceof ChannelInterface || !$taxCategory instanceof TaxCategoryInterface) {
            $io->error('Brak kanału AGROSELLO lub kategorii podatkowej vat23 – najpierw wczytaj fixtury agrosello.');

            return Command::FAILURE;
        }

        $created = 0;
        foreach (self::NEW_PRODUCTS as $code => [$name, $price, $stock, $taxonCode, $short]) {
            if (null !== $this->product($code)) {
                continue;
            }
            $this->createProduct($code, $name, $price, $stock, $taxonCode, $short, $channel, $taxCategory);
            ++$created;
        }
        $this->entityManager->flush();

        $updated = 0;
        foreach (self::PARTS as $code => [$quality, $group, $numbers, $dims, $supplierStock, $leadDays, $deposit]) {
            $product = $this->product($code);
            if (null === $product) {
                continue;
            }
            $product->setPartQuality($quality);
            $product->setInterchangeGroup($group);
            if (null !== $numbers) {
                $product->setPartNumbersText($numbers);
            }
            [$d, $outer, $b, $l] = $dims ?? [null, null, null, null];
            $product->setDimInner(null !== $d ? (float) $d : null);
            $product->setDimOuter(null !== $outer ? (float) $outer : null);
            $product->setDimWidth(null !== $b ? (float) $b : null);
            $product->setDimLength(null !== $l ? (float) $l : null);
            $product->setCoreDeposit($deposit);
            foreach ($product->getVariants() as $variant) {
                if ($variant instanceof ProductVariant) {
                    $variant->setSupplierOnHand($supplierStock);
                    $variant->setSupplierLeadDays($leadDays);
                    $variant->setSupplierUpdatedAt(new \DateTimeImmutable());
                }
            }
            ++$updated;
        }
        $this->entityManager->flush();

        $kits = $this->loadKits();
        $this->loadQuestion();
        $this->entityManager->flush();

        $io->success(sprintf('Utworzono %d produktów, uzupełniono dane %d produktów, zestawy: %d.', $created, $updated, $kits));

        return Command::SUCCESS;
    }

    private function createProduct(string $code, string $name, int $price, int $stock, ?string $taxonCode, string $short, ChannelInterface $channel, TaxCategoryInterface $taxCategory): void
    {
        /** @var Product $product */
        $product = $this->productFactory->createWithVariant();
        $product->setCode($code);
        $product->setCurrentLocale('pl_PL');
        $product->setFallbackLocale('pl_PL');
        $product->setName($name);
        $product->setSlug((new AsciiSlugger('pl'))->slug(mb_strtolower($name))->toString());
        $product->setShortDescription($short);
        $product->setDescription('Produkt demonstracyjny. ' . $short);
        $product->addChannel($channel);
        $product->setEnabled(true);

        $taxon = $this->taxonFor($taxonCode, $name);
        if (null !== $taxon) {
            $product->setMainTaxon($taxon);
            /** @var ProductTaxonInterface $productTaxon */
            $productTaxon = $this->productTaxonFactory->createNew();
            $productTaxon->setTaxon($taxon);
            $productTaxon->setProduct($product);
            $product->addProductTaxon($productTaxon);
        }

        /** @var ProductVariant $variant */
        $variant = $product->getVariants()->first();
        $variant->setCode($code);
        $variant->setCurrentLocale('pl_PL');
        $variant->setName($name);
        $variant->setOnHand($stock);
        $variant->setTracked(true);
        $variant->setTaxCategory($taxCategory);
        $variant->setShippingRequired(true);

        /** @var ChannelPricingInterface $pricing */
        $pricing = $this->channelPricingFactory->createNew();
        $pricing->setChannelCode($channel->getCode());
        $pricing->setPrice($price);
        $pricing->setOriginalPrice($price);
        $variant->addChannelPricing($pricing);

        $this->entityManager->persist($product);
    }

    private function taxonFor(?string $code, string $name): ?TaxonInterface
    {
        $code ??= match (true) {
            str_contains($name, 'Łożysko') => 'naped_lozyska',
            str_contains($name, 'Simmering') => 'uszczelnienia_simmeringi',
            default => null,
        };
        if (null === $code) {
            return null;
        }
        $repository = $this->entityManager->getRepository(\App\Entity\Taxonomy\Taxon::class);
        $taxon = $repository->findOneBy(['code' => $code]);
        if (null === $taxon) {
            // nie znamy dokladnego kodu kategorii - szukamy po fragmencie
            $taxon = $this->entityManager->createQueryBuilder()->select('t')->from(\App\Entity\Taxonomy\Taxon::class, 't')
                ->where('t.code LIKE :c')->setParameter('c', $code . '%')->setMaxResults(1)->getQuery()->getOneOrNullResult();
        }

        return $taxon instanceof TaxonInterface ? $taxon : null;
    }

    private function product(string $code): ?Product
    {
        $product = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => $code]);

        return $product instanceof Product ? $product : null;
    }

    private function loadKits(): int
    {
        $kits = [
            ['przeglad-c360-250-mth', 'Przegląd Ursus C-360 – co 250 mth', 'co 250 mth', 'ursus-c-360', 5.0, 'Filtr oleju, pasek klinowy i olej do uzupełnienia – podstawowy przegląd okresowy.', [['DEMO-002', 1], ['DEMO-007', 1], ['DEMO-010', 1]]],
            ['naprawa-pompy-wody-mtz', 'Zestaw naprawczy pompy wody MTZ-80/82', 'przy wycieku z pompy', 'mtz-80-82', 7.0, 'Łożyska, simmering i pasek do regeneracji pompy wody zamiast kupowania nowej.', [['DEMO-006', 2], ['DEMO-013', 1], ['DEMO-007', 1]]],
        ];
        $count = 0;
        foreach ($kits as $position => [$slug, $name, $interval, $machineSlug, $discount, $description, $items]) {
            $kit = $this->entityManager->getRepository(\App\Entity\Shop\ServiceKit::class)->findOneBy(['slug' => $slug]);
            if (null !== $kit) {
                $this->entityManager->remove($kit);
                $this->entityManager->flush();
            }
            $kit = new \App\Entity\Shop\ServiceKit($name, $slug);
            $kit->setInterval($interval);
            $kit->setDescription($description);
            $kit->setDiscountPercent($discount);
            $kit->setPosition($position);
            $kit->setMachine($this->entityManager->getRepository(\App\Entity\Catalog\CatalogMachine::class)->findOneBy(['slug' => $machineSlug]));
            foreach ($items as [$code, $quantity]) {
                $product = $this->product($code);
                if (null !== $product) {
                    $kit->addItem(new \App\Entity\Shop\ServiceKitItem($product, $quantity));
                }
            }
            $this->entityManager->persist($kit);
            ++$count;
        }

        return $count;
    }

    private function loadQuestion(): void
    {
        $product = $this->product('DEMO-001');
        if (null === $product || [] !== $this->entityManager->getRepository(\App\Entity\Shop\ProductQuestion::class)->findBy(['product' => $product])) {
            return;
        }
        $question = new \App\Entity\Shop\ProductQuestion($product, 'Marek', 'demo@example.com', 'Czy ta pompa pasuje do MTZ-82 z silnikiem D-243 z 1992 roku?');
        $question->setAnswer('Tak – pompa pasuje do silników D-240 i D-243 w MTZ-80/82. Przy zamówieniu warto wymienić też pasek klinowy, jeśli ma pęknięcia.', true);
        $this->entityManager->persist($question);
    }
}
