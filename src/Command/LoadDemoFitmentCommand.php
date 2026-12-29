<?php

declare(strict_types=1);

namespace App\Command;

use App\Entity\Catalog\CatalogMachine;
use App\Entity\Channel\Channel;
use App\Entity\Fitment\Engine;
use App\Entity\Fitment\Fitment;
use App\Entity\Fitment\MachineVariant;
use App\Entity\Fitment\SimilarPart;
use App\Entity\Product\Product;
use App\Entity\Product\ProductAttribute;
use App\Entity\Product\ProductImage;
use App\Entity\Product\ProductVariant;
use App\Entity\Taxation\TaxCategory;
use App\Entity\Taxonomy\Taxon;
use App\Fitment\PartPlace as P;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Core\Model\ChannelPricingInterface;
use Sylius\Component\Core\Model\ProductTaxonInterface;
use Sylius\Component\Core\Uploader\ImageUploaderInterface;
use Sylius\Component\Product\Factory\ProductFactoryInterface;
use Sylius\Component\Product\Model\ProductAttributeValueInterface;
use Sylius\Resource\Factory\FactoryInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\File\File;
use Symfony\Component\String\Slugger\AsciiSlugger;

/**
 * Dane na prezentacje doboru czesci: silniki, maszyny, asortyment z ilustracjami, dopasowania i czesci podobne.
 * Dopasowania sa POKAZOWE - przed sprzedaza musi je potwierdzic specjalista.
 * Uruchamiac po app:catalog:load-demo i app:demo:load-extras. Mozna powtarzac: zeruje tylko dopasowania i czesci podobne.
 */
#[AsCommand(name: 'app:demo:load-fitment', description: 'Wczytuje pokazowe maszyny, silniki, części z ilustracjami i dopasowania.')]
final class LoadDemoFitmentCommand extends Command
{
    private const EXPERT = 'Specjalista AgroSello';

    /** kod => [marka, cylindry, po czym poznac] */
    private const ENGINES = [
        'S-312' => ['Ursus', 2, 'Dwa wtryskiwacze.'],
        'S-4003' => ['Ursus', 4, 'Cztery wtryskiwacze w rzędzie, dłuższa maska.'],
        'AD3.152' => ['Perkins', 3, 'Trzy wtryskiwacze, często napis „Perkins” na pokrywie.'],
        'D-240' => ['MMZ', 4, 'Oznaczenie D-240 na tabliczce bloku.'],
        'D-243' => ['MMZ', 4, 'Oznaczenie D-243 na tabliczce bloku.'],
        'Z-5201' => ['Zetor', 3, 'Trzy wtryskiwacze.'],
        'Z-7201' => ['Zetor', 4, 'Cztery wtryskiwacze.'],
        'D-21' => ['WTZ', 2, 'Silnik chłodzony powietrzem.'],
        'SW-400' => ['WSK', 6, null],
    ];

    /** slug => [marka, model, nazwa, silnik, katalog, ilustracja, zapisy nazwy] */
    private const VARIANTS = [
        'ursus-c-330' => ['Ursus', 'C-330', 'C-330', 'S-312', null, 'red', 'C-330, C330, 330'],
        'ursus-c-330m' => ['Ursus', 'C-330M', 'C-330M', 'S-312', null, 'red', 'C-330M, C330 M'],
        'ursus-c-360' => ['Ursus', 'C-360', 'C-360', 'S-4003', 'ursus-c-360', 'orange', 'C-360, C360, 360'],
        'ursus-c-360-3p' => ['Ursus', 'C-360', 'C-360-3P', 'AD3.152', null, 'red-cab', 'C-360-3P, C360 3P, 360 3P, C-360, C360, 360'],
        'ursus-2812' => ['Ursus', '2812', '2812', 'AD3.152', null, 'red-cab', '2812'],
        'mtz-80-82' => ['MTZ', '80 / 82', '80/82', 'D-240', 'mtz-80-82', 'blue-cab', 'MTZ-80, MTZ-82, MTZ 80/82'],
        'mtz-80-82-d243' => ['MTZ', '80 / 82', '80/82 (D-243)', 'D-243', 'mtz-80-82', 'red-cab', 'MTZ-80, MTZ-82, MTZ 80/82, D-243'],
        'zetor-5211' => ['Zetor', '5211', '5211', 'Z-5201', null, 'red-cab', '5211'],
        'zetor-7211' => ['Zetor', '7211', '7211', 'Z-7201', null, 'red-cab', '7211'],
        'massey-ferguson-255' => ['Massey Ferguson', 'MF 255', 'MF 255', 'AD3.152', null, 'red', 'MF 255, MF255'],
        'pronar-82a' => ['Pronar', '82A', '82A', 'D-243', null, 'red-cab', '82A'],
        'wladimirec-t-25a' => ['Władimirec', 'T-25A', 'T-25A', 'D-21', null, 'blue', 'T-25A, T-25, T25'],
        'bizon-z056' => ['Bizon', 'Z056', 'Z056 Super', 'SW-400', null, 'none', 'Z056, Z-056'],
        'sipma-z-224' => ['Sipma', 'Z-224', 'Z-224', null, 'prasa-z-224', 'none', 'Z-224, Z224'],
    ];

    /**
     * Nowe produkty: kod => [nazwa, cena gr, cena przed obnizka gr|null, stan, u dostawcy, kategoria, opis, nr katalogowy, jakosc, grupa zamiennosci|null, ilustracja].
     */
    private const PRODUCTS = [
        // chlodzenie - Ursus C-330
        'AS-1001' => ['Przewód chłodnicy górny Ursus C-330, wzmocniony', 1490, null, 24, 80, 'ciagniki_ursus_c330', 'Gumowy przewód układu chłodzenia ze zbrojeniem tkaniną.', '50017031', 'premium', null, 'przewod-gorny'],
        'AS-1002' => ['Przewód chłodnicy dolny Ursus C-330, wzmocniony', 1790, null, 18, 60, 'ciagniki_ursus_c330', 'Gumowy przewód układu chłodzenia ze zbrojeniem tkaniną.', '50017062', 'premium', null, 'przewod-dolny'],
        'AS-1003' => ['Przewód termostatu Ursus C-330', 990, null, 30, 90, 'ciagniki_ursus_c330', 'Krótki przewód elastyczny między termostatem a pompą wody, układ chłodzenia.', '50007400', 'premium', null, 'przewod-termostatu'],
        // chlodzenie - Ursus C-360 (S-4003)
        'AS-1011' => ['Przewód chłodnicy górny Ursus C-360', 1690, null, 22, 70, 'ciagniki_ursus_c330', 'Górny przewód układu chłodzenia: od termostatu do chłodnicy.', 'AS-360-G', 'premium', null, 'przewod-gorny'],
        'AS-1012' => ['Przewód chłodnicy dolny Ursus C-360, zbrojony', 1990, null, 16, 60, 'ciagniki_ursus_c330', 'Dolny przewód układu chłodzenia: od chłodnicy do pompy wody.', 'AS-360-D', 'premium', 'przewod-dolny-c360', 'przewod-dolny'],
        'AS-1013' => ['Przewód chłodnicy dolny Ursus C-360, silikonowy', 4990, 5900, 7, 20, 'ciagniki_ursus_c330', 'Silikon czterowarstwowy, odporny na starzenie i wysoką temperaturę. Układ chłodzenia.', 'AS-360-DS', 'premium', 'przewod-dolny-c360', 'przewod-premium'],
        'AS-1014' => ['Przewód termostatu Ursus C-360', 1190, null, 0, 45, 'ciagniki_ursus_c330', 'Krótki przewód elastyczny termostatu, układ chłodzenia.', 'AS-360-T', 'economy', null, 'przewod-termostatu'],
        'AS-1015' => ['Komplet przewodów chłodnicy Ursus C-360', 4490, 4870, 12, 30, 'ciagniki_ursus_c330', 'Górny, dolny i przewód termostatu w jednym zestawie, z opaskami. Układ chłodzenia.', 'AS-360-KPL', 'premium', null, 'komplet'],
        'AS-1016' => ['Pompa wody Ursus C-360 kompletna', 18900, null, 9, 25, 'ciagniki_ursus_c330', 'Pompa z kołem pasowym do silnika S-4003. Układ chłodzenia.', 'AS-PW-4003', 'premium', 'pompa-wody-s4003', 'pompa-wody'],
        'AS-1017' => ['Pompa wody Ursus C-360, ekonomiczna', 12900, null, 14, 40, 'ciagniki_ursus_c330', 'Tańszy zamiennik do silnika S-4003. Układ chłodzenia.', 'AS-PW-4003E', 'economy', 'pompa-wody-s4003', 'pompa-wody-eko'],
        'AS-1018' => ['Chłodnica wody Ursus C-360, 5-rzędowa', 64900, 69900, 4, 10, 'ciagniki_ursus_c330', 'Rdzeń miedziany, większa wydajność przy pracy w upale. Układ chłodzenia.', 'AS-CH-360', 'premium', null, 'chlodnica'],
        'AS-1019' => ['Pasek klinowy wentylatora Ursus C-360', 1890, null, 40, 150, 'naped_paski', 'Napęd wentylatora i pompy wody. Układ chłodzenia.', 'AS-PK-360', 'premium', null, 'pasek'],
        // chlodzenie - Perkins 3-cyl.
        'AS-1021' => ['Pompa wody Ursus C-360-3P / MF 255', 24900, null, 6, 18, 'ciagniki_ursus_mf', 'Pompa z kołem na jeden pasek, do silnika Perkins AD3.152. Układ chłodzenia.', '41312874', 'premium', null, 'pompa-wody-3p'],
        'AS-1022' => ['Przewód chłodnicy górny Ursus C-360-3P', 1890, null, 11, 35, 'ciagniki_ursus_mf', 'Górny przewód układu chłodzenia do wersji z silnikiem Perkins.', 'AS-3P-G', 'premium', null, 'przewod-gorny'],
        'AS-1023' => ['Przewód chłodnicy dolny Ursus C-360-3P', 2190, null, 8, 35, 'ciagniki_ursus_mf', 'Dolny przewód układu chłodzenia do wersji z silnikiem Perkins.', 'AS-3P-D', 'premium', null, 'przewod-dolny'],
        'AS-1024' => ['Termostat 82°C Perkins 3-cylindrowy', 3490, null, 13, 50, 'ciagniki_ursus_mf', 'Termostat z uszczelką, układ chłodzenia.', 'AS-TH-3P', 'premium', null, 'termostat'],
        // chlodzenie - MTZ i Zetor
        'AS-1031' => ['Przewód chłodnicy górny MTZ 80/82', 2290, null, 20, 60, 'ciagniki_mtz', 'Górny przewód układu chłodzenia.', 'AS-MTZ-G', 'premium', null, 'przewod-gorny'],
        'AS-1032' => ['Przewód chłodnicy dolny MTZ 80/82', 2490, null, 17, 60, 'ciagniki_mtz', 'Dolny przewód układu chłodzenia.', 'AS-MTZ-D', 'premium', null, 'przewod-dolny'],
        'AS-1033' => ['Termostat 80°C MTZ 80/82', 2990, null, 26, 80, 'ciagniki_mtz', 'Termostat układu chłodzenia do silników D-240 i D-243.', 'AS-TH-240', 'premium', null, 'termostat'],
        'AS-1034' => ['Chłodnica wody MTZ 80/82', 89900, null, 3, 8, 'ciagniki_mtz', 'Rdzeń miedziany, zbiorniki stalowe. Układ chłodzenia.', 'AS-CH-MTZ', 'premium', null, 'chlodnica'],
        'AS-1041' => ['Przewód chłodnicy górny Zetor 5211', 2690, null, 9, 25, 'ciagniki_zetor', 'Górny przewód układu chłodzenia.', 'AS-Z52-G', 'premium', null, 'przewod-gorny'],
        'AS-1042' => ['Przewód chłodnicy dolny Zetor 7211', 2890, null, 5, 25, 'ciagniki_zetor', 'Dolny przewód układu chłodzenia.', 'AS-Z72-D', 'premium', null, 'przewod-dolny'],
        // filtry
        'AS-2001' => ['Filtr oleju Perkins 3-cylindrowy', 2990, null, 45, 200, 'filtry_oleju', 'Filtr puszkowy do C-360-3P, MF 255 i 2812.', 'AS-FO-3P', 'premium', null, 'filtr-oleju-3p'],
        'AS-2002' => ['Filtr paliwa Ursus C-330 / C-360', 1290, null, 60, 250, 'filtry_paliwa', 'Wkład filtra paliwa.', 'AS-FP-360', 'premium', null, 'filtr-wklad'],
        'AS-2003' => ['Filtr paliwa MTZ 80/82', 1590, null, 38, 180, 'filtry_paliwa', 'Filtr dokładnego oczyszczania paliwa.', 'AS-FP-240', 'premium', null, 'filtr-paliwa'],
        'AS-2004' => ['Filtr powietrza Zetor 5211 / 7211', 7900, null, 10, 40, 'filtry_powietrza', 'Suchy wkład filtra powietrza z siatką ochronną.', 'AS-FA-Z', 'premium', null, 'filtr-powietrza'],
        'AS-2005' => ['Filtr powietrza MTZ 80/82', 6900, 7900, 15, 60, 'filtry_powietrza', 'Suchy wkład filtra powietrza z siatką ochronną.', 'AS-FA-240', 'premium', null, 'filtr-powietrza'],
        // rozruch
        'AS-3001' => ['Rozrusznik Ursus C-360, 12V', 52900, null, 5, 12, 'elektryka_rozruch', 'Rozrusznik z reduktorem do silnika S-4003.', 'AS-RR-4003', 'premium', null, 'rozrusznik'],
        'AS-3002' => ['Alternator 14V 55A Ursus C-360 / C-330', 31900, 34900, 7, 22, 'elektryka_rozruch', 'Alternator z kołem pasowym, zamiast prądnicy.', 'AS-AL-55', 'premium', null, 'alternator'],
        'AS-3003' => ['Alternator 14V MTZ 80/82', 36900, null, 4, 15, 'elektryka_rozruch', 'Alternator z kołem pasowym do silników D-240 i D-243.', 'AS-AL-240', 'premium', null, 'alternator'],
        // hamulce i sprzeglo
        'AS-4001' => ['Szczęki hamulcowe Ursus C-360, komplet', 15900, null, 8, 26, 'ciagniki_ursus_c330', 'Dwie szczęki z nitowaną okładziną.', 'AS-SH-360', 'premium', null, 'szczeki'],
        'AS-4002' => ['Tarcza hamulcowa MTZ 80/82', 8900, null, 14, 40, 'ciagniki_mtz', 'Tarcza z okładziną cierną.', 'AS-TH-80', 'premium', null, 'tarcza-hamulcowa'],
        'AS-4003' => ['Tarcza sprzęgła Ursus C-360', 21900, null, 6, 18, 'ciagniki_ursus_c330', 'Tarcza z tłumikami drgań.', 'AS-TS-360', 'premium', null, 'tarcza-sprzegla'],
        'AS-4004' => ['Tarcza sprzęgła MTZ 80/82', 24900, null, 5, 20, 'ciagniki_mtz', 'Tarcza z tłumikami drgań.', 'AS-TS-80', 'premium', null, 'tarcza-sprzegla'],
        // hydraulika
        'AS-5001' => ['Pompa hydrauliczna podnośnika Ursus C-330 / C-360', 34900, null, 6, 14, 'hydraulika_pompy', 'Pompa zębata podnośnika.', 'AS-PH-360', 'premium', null, 'pompa-hydrauliczna'],
        'AS-5002' => ['Pompa hydrauliczna MTZ 80/82, 32 cm³', 28900, null, 11, 30, 'hydraulika_pompy', 'Pompa zębata, obroty prawe.', 'AS-PH-32', 'premium', null, 'pompa-hydrauliczna'],
    ];

    /** Produkty z poprzednich danych pokazowych: kod => [ilustracja, nr katalogowy uzupelniany, gdy go brak]. */
    private const EXISTING = [
        'DEMO-001' => ['pompa-wody', null], 'DEMO-002' => ['filtr-oleju', null], 'DEMO-003' => ['silownik', null], 'DEMO-004' => ['waz-hydrauliczny', null],
        'DEMO-005' => ['wal', null], 'DEMO-006' => ['lozysko', null], 'DEMO-007' => ['pasek-dlugi', null], 'DEMO-008' => ['lampa', null],
        'DEMO-009' => ['akumulator', null], 'DEMO-010' => ['olej', null], 'DEMO-011' => ['noz', null], 'DEMO-012' => ['zab', null],
        'DEMO-013' => ['simmering', null], 'DEMO-014' => ['rozrusznik', null], 'DEMO-015' => ['szybkozlacze', null], 'DEMO-016' => ['rekawice', null],
        'DEMO-017' => ['pompa-wody', 'WP-240P'], 'DEMO-018' => ['pompa-wody-eko', 'WP-240E'], 'DEMO-019' => ['rozrusznik-reg', 'ST-28R-REG'],
        'DEMO-020' => ['lozysko-markowe', '6206-2RSH'], 'DEMO-021' => ['lozysko', '6205-2RS'], 'DEMO-022' => ['lozysko', '6305-2RS'],
        'DEMO-023' => ['simmering', '85x110x10'], 'DEMO-024' => ['filtr-oleju-eko', 'FO-360E'],
    ];

    private const PROPOSED = Fitment::STATUS_PROPOSED;
    private const YES = Fitment::STATUS_CONFIRMED;
    private const NO = Fitment::STATUS_REJECTED;

    public function __construct(
        private readonly EntityManagerInterface $em,
        private readonly ImageUploaderInterface $imageUploader,
        #[Autowire(service: 'sylius.factory.product')]
        private readonly ProductFactoryInterface $productFactory,
        #[Autowire(service: 'sylius.factory.channel_pricing')]
        private readonly FactoryInterface $channelPricingFactory,
        #[Autowire(service: 'sylius.factory.product_taxon')]
        private readonly FactoryInterface $productTaxonFactory,
        #[Autowire(service: 'sylius.factory.product_attribute_value')]
        private readonly FactoryInterface $attributeValueFactory,
        #[Autowire('%kernel.project_dir%/etc/demo/parts')]
        private readonly string $imageDir,
    ) {
        parent::__construct();
    }

    /**
     * Dopasowania: [kod produktu, cel, miejsce, status, uwaga].
     * Cel: "v:slug" maszyna, "e:kod" silnik (wszystkie maszyny z tym silnikiem), "*" uniwersalna.
     *
     * @return list<array{0: string, 1: string, 2: P, 3: string, 4?: string}>
     */
    private function fitments(): array
    {
        $rows = [
            ['AS-1001', 'v:ursus-c-330', P::HoseUpper, self::YES], ['AS-1001', 'v:ursus-c-330m', P::HoseUpper, self::YES],
            ['AS-1002', 'v:ursus-c-330', P::HoseLower, self::YES], ['AS-1002', 'v:ursus-c-330m', P::HoseLower, self::YES],
            ['AS-1003', 'v:ursus-c-330', P::HoseThermostat, self::YES], ['AS-1003', 'v:ursus-c-330m', P::HoseThermostat, self::PROPOSED],
            ['AS-1011', 'v:ursus-c-360', P::HoseUpper, self::YES],
            ['AS-1011', 'v:ursus-c-360-3p', P::HoseUpper, self::NO, 'Inny silnik i inne króćce. Do 3P zamów przewód AS-3P-G.'],
            ['AS-1012', 'v:ursus-c-360', P::HoseLower, self::YES, 'Najczęściej wymieniany. Sprawdź też opaski.'],
            ['AS-1012', 'v:ursus-c-360-3p', P::HoseLower, self::NO, 'Inny silnik i inne króćce. Do 3P zamów przewód AS-3P-D.'],
            ['AS-1013', 'v:ursus-c-360', P::HoseLower, self::YES],
            ['AS-1014', 'v:ursus-c-360', P::HoseThermostat, self::YES], ['AS-1015', 'v:ursus-c-360', P::HoseSet, self::YES, 'Taniej niż trzy przewody osobno.'],
            ['AS-1016', 'e:S-4003', P::WaterPump, self::YES], ['AS-1017', 'e:S-4003', P::WaterPump, self::YES],
            ['AS-1016', 'v:ursus-c-360-3p', P::WaterPump, self::NO, 'C-360-3P ma silnik Perkins. Właściwa pompa: 41312874.'],
            ['AS-1017', 'v:ursus-c-360-3p', P::WaterPump, self::NO, 'C-360-3P ma silnik Perkins. Właściwa pompa: 41312874.'],
            ['AS-1018', 'v:ursus-c-360', P::Radiator, self::YES], ['AS-1018', 'v:ursus-c-360-3p', P::Radiator, self::PROPOSED],
            ['AS-1019', 'e:S-4003', P::FanBelt, self::YES],
            ['AS-1021', 'e:AD3.152', P::WaterPump, self::YES, 'Koło na jeden pasek. Porównaj ze starą pompą.'],
            ['AS-1021', 'v:ursus-c-360', P::WaterPump, self::NO, 'To pompa do wersji 3P (Perkins).'],
            ['AS-1022', 'v:ursus-c-360-3p', P::HoseUpper, self::YES], ['AS-1023', 'v:ursus-c-360-3p', P::HoseLower, self::YES],
            ['AS-1023', 'v:ursus-2812', P::HoseLower, self::PROPOSED], ['AS-1024', 'e:AD3.152', P::Thermostat, self::YES],
            ['AS-1031', 'v:mtz-80-82', P::HoseUpper, self::YES], ['AS-1031', 'v:mtz-80-82-d243', P::HoseUpper, self::YES],
            ['AS-1032', 'v:mtz-80-82', P::HoseLower, self::YES], ['AS-1032', 'v:mtz-80-82-d243', P::HoseLower, self::YES],
            ['AS-1032', 'v:pronar-82a', P::HoseLower, self::PROPOSED],
            ['AS-1034', 'v:mtz-80-82', P::Radiator, self::YES], ['AS-1034', 'v:mtz-80-82-d243', P::Radiator, self::YES],
            ['AS-1034', 'v:pronar-82a', P::Radiator, self::PROPOSED],
            ['AS-1041', 'v:zetor-5211', P::HoseUpper, self::YES], ['AS-1041', 'v:zetor-7211', P::HoseUpper, self::PROPOSED],
            ['AS-1042', 'v:zetor-7211', P::HoseLower, self::YES], ['AS-1042', 'v:zetor-5211', P::HoseLower, self::PROPOSED],
            ['DEMO-002', 'e:S-4003', P::OilFilter, self::YES, 'Wymiana co 250 mth.'], ['DEMO-024', 'e:S-4003', P::OilFilter, self::YES],
            ['DEMO-002', 'v:ursus-c-360-3p', P::OilFilter, self::NO, 'C-360-3P ma silnik Perkins. Właściwy filtr: AS-FO-3P.'],
            ['AS-2001', 'e:AD3.152', P::OilFilter, self::YES],
            ['AS-2002', 'e:S-4003', P::FuelFilter, self::YES], ['AS-2002', 'e:S-312', P::FuelFilter, self::YES],
            ['AS-2004', 'v:zetor-5211', P::AirFilter, self::YES], ['AS-2004', 'v:zetor-7211', P::AirFilter, self::YES],
            ['AS-3001', 'e:S-4003', P::Starter, self::YES], ['AS-3002', 'e:S-4003', P::Alternator, self::YES], ['AS-3002', 'e:S-312', P::Alternator, self::YES],
            ['DEMO-009', 'v:mtz-80-82', P::Battery, self::YES], ['DEMO-009', 'v:mtz-80-82-d243', P::Battery, self::YES],
            ['DEMO-009', 'v:ursus-c-360', P::Battery, self::YES], ['DEMO-009', 'v:zetor-7211', P::Battery, self::YES], ['DEMO-009', 'v:zetor-5211', P::Battery, self::PROPOSED],
            ['AS-4001', 'v:ursus-c-360', P::BrakeShoe, self::YES], ['AS-4001', 'v:ursus-c-360-3p', P::BrakeShoe, self::YES],
            ['AS-4002', 'v:mtz-80-82', P::BrakeDisc, self::YES], ['AS-4002', 'v:mtz-80-82-d243', P::BrakeDisc, self::YES], ['AS-4002', 'v:pronar-82a', P::BrakeDisc, self::PROPOSED],
            ['AS-4003', 'v:ursus-c-360', P::ClutchDisc, self::YES], ['AS-4004', 'v:mtz-80-82', P::ClutchDisc, self::YES], ['AS-4004', 'v:mtz-80-82-d243', P::ClutchDisc, self::YES],
            ['AS-5001', 'v:ursus-c-330', P::HydraulicPump, self::YES], ['AS-5001', 'v:ursus-c-330m', P::HydraulicPump, self::YES],
            ['AS-5001', 'v:ursus-c-360', P::HydraulicPump, self::YES], ['AS-5001', 'v:ursus-c-360-3p', P::HydraulicPump, self::YES],
            ['AS-5002', 'v:mtz-80-82', P::HydraulicPump, self::YES], ['AS-5002', 'v:mtz-80-82-d243', P::HydraulicPump, self::YES],
            ['DEMO-007', 'v:bizon-z056', P::Belt, self::YES], ['DEMO-013', 'v:mtz-80-82', P::Seal, self::YES], ['DEMO-013', 'v:wladimirec-t-25a', P::Seal, self::YES],
            ['DEMO-003', '*', P::Cylinder, self::YES], ['DEMO-004', '*', P::HydraulicHose, self::YES], ['DEMO-015', '*', P::Coupling, self::YES],
            ['DEMO-010', '*', P::HydraulicOil, self::YES], ['DEMO-008', '*', P::Light, self::YES], ['DEMO-005', '*', P::Shaft, self::YES],
            ['DEMO-006', '*', P::Bearing, self::YES], ['DEMO-020', '*', P::Bearing, self::YES], ['DEMO-021', '*', P::Bearing, self::YES], ['DEMO-022', '*', P::Bearing, self::YES],
            ['DEMO-012', '*', P::Tine, self::YES], ['DEMO-011', '*', P::Blade, self::YES],
        ];
        // Osprzet silnikow MMZ: przypisany do silnika, wiec obejmuje MTZ i kazda inna maszyne z tym silnikiem.
        foreach (['D-240', 'D-243'] as $engine) {
            foreach (['DEMO-001' => P::WaterPump, 'DEMO-017' => P::WaterPump, 'DEMO-018' => P::WaterPump, 'AS-1033' => P::Thermostat, 'AS-2003' => P::FuelFilter,
                'AS-2005' => P::AirFilter, 'DEMO-014' => P::Starter, 'DEMO-019' => P::Starter, 'AS-3003' => P::Alternator] as $code => $place) {
                $rows[] = [$code, 'e:' . $engine, $place, self::YES];
            }
        }

        return $rows;
    }

    /** [kod, kod podobnej, czym sie rozni] - wpisywane w obie strony osobno, bo roznica jest kierunkowa. */
    private const SIMILAR = [
        ['AS-1012', 'AS-1023', 'Do wersji C-360-3P z silnikiem Perkins. Inny kształt końcówek.'],
        ['AS-1023', 'AS-1012', 'Do C-360 z silnikiem S-4003. Inny kształt końcówek.'],
        ['AS-1012', 'AS-1015', 'Komplet trzech przewodów. Opłaca się, gdy stare są równie zużyte.'],
        ['AS-1016', 'AS-1021', 'Pompa do silnika Perkins (C-360-3P, MF 255). Nie jest zamiennikiem.'],
        ['AS-1021', 'AS-1016', 'Pompa do silnika S-4003 (C-360). Nie jest zamiennikiem.'],
        ['DEMO-013', 'DEMO-023', 'Te same średnice, węższy o 2 mm (10 zamiast 12 mm).'],
        ['DEMO-023', 'DEMO-013', 'Te same średnice, szerszy o 2 mm (12 zamiast 10 mm).'],
        ['DEMO-006', 'DEMO-021', 'Mniejsze: otwór 25 mm zamiast 30 mm, średnica 52 mm.'],
        ['DEMO-006', 'DEMO-022', 'Ta sama średnica zewnętrzna 62 mm, ale otwór 25 mm.'],
        ['DEMO-002', 'AS-2001', 'Filtr do silnika Perkins (C-360-3P). Inny gwint.'],
        ['AS-1001', 'AS-1011', 'Przewód do C-360, dłuższy.'],
    ];

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $io = new SymfonyStyle($input, $output);
        $channel = $this->em->getRepository(Channel::class)->findOneBy(['code' => 'AGROSELLO']);
        $tax = $this->em->getRepository(TaxCategory::class)->findOneBy(['code' => 'vat23']);
        if (null === $channel || null === $tax) {
            $io->error('Najpierw wczytaj fixtury: sylius:fixtures:load agrosello.');

            return Command::FAILURE;
        }

        $this->em->createQuery('DELETE FROM ' . SimilarPart::class)->execute();
        $this->em->createQuery('DELETE FROM ' . Fitment::class)->execute();

        $engines = [];
        foreach (self::ENGINES as $code => [$brand, $cylinders, $hint]) {
            $engines[$code] = $this->em->getRepository(Engine::class)->findOneBy(['code' => $code]) ?? new Engine($code, $brand, $cylinders, $hint);
            $this->em->persist($engines[$code]);
        }

        $variants = [];
        foreach (array_keys(self::VARIANTS) as $position => $slug) {
            [$brand, $model, $name, $engine, $catalog, $color, $aliases] = self::VARIANTS[$slug];
            $variant = $this->em->getRepository(MachineVariant::class)->findOneBy(['slug' => $slug])
                ?? new MachineVariant($brand, $model, $name, $slug, null !== $engine ? $engines[$engine] : null);
            $variant->setCatalogMachine(null !== $catalog ? $this->em->getRepository(CatalogMachine::class)->findOneBy(['slug' => $catalog]) : null);
            $variant->setColor($color);
            $variant->setAliases($aliases);
            $variant->setPosition($position);
            $this->em->persist($variant);
            $variants[$slug] = $variant;
        }

        foreach (self::PRODUCTS as $code => $data) {
            $product = $this->product($code) ?? $this->createProduct($code, $data, $channel, $tax);
            $this->setImage($product, $data[10]);
        }
        foreach (self::EXISTING as $code => [$image, $number]) {
            $product = $this->product($code);
            if (null === $product) {
                continue;
            }
            $this->polish($product, $number);
            $this->setImage($product, $image);
        }
        $this->em->flush();

        $texts = [];
        foreach ($this->fitments() as $row) {
            [$code, $target, $place, $status] = $row;
            $product = $this->product($code) ?? throw new \LogicException('Brak produktu ' . $code);
            $key = substr($target, 2);
            $fitment = new Fitment($product, str_starts_with($target, 'v:') ? $variants[$key] : null, str_starts_with($target, 'e:') ? $engines[$key] : null, $place);
            $fitment->setNote($row[4] ?? null);
            $fitment->setSource(self::PROPOSED === $status ? 'Plik dostawcy (dane pokazowe)' : 'Dane pokazowe');
            $fitment->decide($status, self::EXPERT);
            $this->em->persist($fitment);
            if (self::YES === $status && !$fitment->isUniversal()) {
                foreach ($variants as $variant) {
                    if ($fitment->covers($variant)) {
                        $texts[$code][$variant->getFullName()] = true;
                    }
                }
            }
        }
        foreach ($texts as $code => $names) {
            $this->setAttribute($this->product($code), 'pasuje_do', implode(', ', array_keys($names)));
        }
        foreach (self::SIMILAR as [$code, $similar, $difference]) {
            $this->em->persist(new SimilarPart($this->product($code), $this->product($similar), $difference, self::EXPERT));
        }
        $this->em->flush();

        $io->success(sprintf('Silniki: %d, maszyny: %d, produkty: %d, dopasowania: %d, części podobne: %d.', count($engines), count($variants), count(self::PRODUCTS) + count(self::EXISTING), count($this->fitments()), count(self::SIMILAR)));

        return Command::SUCCESS;
    }

    /** @param array{0: string, 1: int, 2: ?int, 3: int, 4: int, 5: string, 6: string, 7: string, 8: string, 9: ?string, 10: string} $data */
    private function createProduct(string $code, array $data, Channel $channel, TaxCategory $tax): Product
    {
        [$name, $price, $original, $stock, $supplier, $taxonCode, $short, $number, $quality, $group] = $data;
        /** @var Product $product */
        $product = $this->productFactory->createWithVariant();
        $product->setCode($code);
        $product->setCurrentLocale('pl_PL');
        $product->setFallbackLocale('pl_PL');
        $product->setName($name);
        $product->setSlug((new AsciiSlugger('pl'))->slug(mb_strtolower($name))->toString());
        $product->setShortDescription($short);
        $product->setDescription($short . ' Przed montażem porównaj część ze starą i sprawdź numer.');
        $product->addChannel($channel);
        $product->setPartQuality($quality);
        $product->setInterchangeGroup($group);

        $taxon = $this->em->getRepository(Taxon::class)->findOneBy(['code' => $taxonCode]) ?? throw new \LogicException('Brak kategorii ' . $taxonCode);
        $product->setMainTaxon($taxon);
        for ($t = $taxon; null !== $t && !$t->isRoot(); $t = $t->getParent()) {
            /** @var ProductTaxonInterface $productTaxon */
            $productTaxon = $this->productTaxonFactory->createNew();
            $productTaxon->setTaxon($t);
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
        $variant->setTaxCategory($tax);
        $variant->setSupplierOnHand($supplier);
        $variant->setSupplierLeadDays(2);
        $variant->setSupplierUpdatedAt(new \DateTimeImmutable());

        /** @var ChannelPricingInterface $pricing */
        $pricing = $this->channelPricingFactory->createNew();
        $pricing->setChannelCode($channel->getCode());
        $pricing->setPrice($price);
        $pricing->setOriginalPrice($original ?? $price);
        $variant->addChannelPricing($pricing);

        $this->em->persist($product);
        $this->setAttribute($product, 'nr_katalogowy', $number);
        $this->setAttribute($product, 'producent', 'AgroSello');
        $this->em->flush();

        return $product;
    }

    /** Usuwa z tresci slady wersji roboczej ("(DEMO)", "Demo Parts"). */
    private function polish(Product $product, ?string $number): void
    {
        foreach ($product->getTranslations() as $translation) {
            $translation->setName(str_replace(' (DEMO)', '', (string) $translation->getName()));
            $translation->setDescription(str_replace('Produkt demonstracyjny. ', '', (string) $translation->getDescription()));
        }
        foreach ($product->getVariants() as $variant) {
            foreach ($variant->getTranslations() as $translation) {
                $translation->setName(str_replace(' (DEMO)', '', (string) $translation->getName()));
            }
        }
        $this->setAttribute($product, 'producent', 'AgroSello');
        if (null !== $number) {
            $this->setAttribute($product, 'nr_katalogowy', $number);
        }
    }

    private function setAttribute(Product $product, string $code, string $text): void
    {
        foreach ($product->getAttributes() as $value) {
            if ($value->getAttribute()?->getCode() === $code) {
                $value->setValue($text);

                return;
            }
        }
        $attribute = $this->em->getRepository(ProductAttribute::class)->findOneBy(['code' => $code]) ?? throw new \LogicException('Brak atrybutu ' . $code);
        /** @var ProductAttributeValueInterface $value */
        $value = $this->attributeValueFactory->createNew();
        $value->setAttribute($attribute);
        $value->setValue($text);
        $product->addAttribute($value);
    }

    private function setImage(Product $product, string $name): void
    {
        if (!$product->getImages()->isEmpty()) {
            return;
        }
        // Uploader przenosi plik, wiec dajemy mu kopie.
        $copy = tempnam(sys_get_temp_dir(), 'part');
        copy($this->imageDir . '/' . $name . '.webp', $copy);
        $image = new ProductImage();
        $image->setType('main');
        $image->setFile(new File($copy));
        $this->imageUploader->upload($image);
        $product->addImage($image);
        @unlink($copy);
    }

    private function product(string $code): ?Product
    {
        return $this->em->getRepository(Product::class)->findOneBy(['code' => $code]);
    }
}
