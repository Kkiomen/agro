<?php

declare(strict_types=1);

namespace App\Command;

use App\Entity\Catalog\CatalogAssembly;
use App\Entity\Catalog\CatalogMachine;
use App\Entity\Catalog\CatalogPosition;
use App\Entity\Product\Product;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Input\InputOption;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;
use Symfony\Component\DependencyInjection\Attribute\Autowire;

/**
 * Wczytuje pokazowe katalogi czesci (rysunki schematyczne + pozycje). Usuwa wszystkie istniejace katalogi.
 */
#[AsCommand(name: 'app:catalog:load-demo', description: 'Wczytuje pokazowe katalogi czesci (usuwa istniejace katalogi).')]
final class LoadDemoCatalogCommand extends Command
{
    private const DIAGRAM_DIR = 'media/catalog/demo/';

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire('%kernel.project_dir%/config/catalog/')]
        private readonly string $sheetDir,
    ) {
        parent::__construct();
    }

    protected function configure(): void
    {
        $this->addOption('only', null, InputOption::VALUE_REQUIRED, 'Adres jednej maszyny do wczytania; pozostale katalogi zostaja bez zmian.');
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $io = new SymfonyStyle($input, $output);

        $only = $input->getOption('only');
        $machines = $this->machines();
        if (null !== $only) {
            $machines = array_filter($machines, static fn (array $m): bool => $m['slug'] === $only);
            if ([] === $machines) {
                $io->error(sprintf('Nie ma pokazowej maszyny „%s”.', $only));

                return Command::FAILURE;
            }
        }

        $repository = $this->entityManager->getRepository(CatalogMachine::class);
        foreach (null === $only ? $repository->findAll() : $repository->findBy(['slug' => $only]) as $machine) {
            $this->entityManager->remove($machine);
        }
        $this->entityManager->flush();

        foreach ($machines as $index => $data) {
            $machine = new CatalogMachine($data['name'], $data['slug'], $data['brand'], $data['badge'], $data['type']);
            $machine->setSubtitle($data['subtitle']);
            $machine->setDescription($data['description']);
            $machine->setPosition($index - 1); // kosiarka z pelna tablica jako pierwsza

            foreach ($data['assemblies'] as $assemblyIndex => $assemblyData) {
                $assembly = new CatalogAssembly($assemblyData['name'], $assemblyData['slug'], self::DIAGRAM_DIR . $assemblyData['diagram']);
                $assembly->setGroupNumber($assemblyData['group']);
                $assembly->setNote($assemblyData['note'] ?? null);
                $assembly->setPosition($assemblyIndex);
                $assembly->setCompleteProduct($this->product($assemblyData['complete'] ?? null));

                $assembly->setDrawingNumber($assemblyData['drawing'] ?? null);

                foreach ($this->sheet($assemblyData['sheet'] ?? null) as $row) {
                    [$x, $y] = array_shift($row['spots']);
                    $position = new CatalogPosition($row['number'], (float) $x, (float) $y, $row['name']);
                    $position->setOemNumber($row['drawing']);
                    $position->setQuantity($row['quantity']);
                    $position->setNote($row['note']);
                    $position->setExtraSpots($row['spots']);
                    $assembly->addPosition($position);
                }

                foreach ($assemblyData['positions'] ?? [] as [$number, $x, $y, $name, $oem, $quantity, $productCode]) {
                    $position = new CatalogPosition((string) $number, $x / 10, $y / 6.4, $name);
                    $position->setOemNumber($oem);
                    $position->setQuantity($quantity);
                    $position->setProduct($this->product($productCode));
                    $assembly->addPosition($position);
                }

                $machine->addAssembly($assembly);
            }

            $this->entityManager->persist($machine);
        }

        $this->entityManager->flush();
        $io->success('Wczytano pokazowe katalogi części.');

        return Command::SUCCESS;
    }

    /**
     * Pozycje z pliku wygenerowanego przez tools/catalog-diagrams/build.mjs.
     *
     * @return list<array{number: string, drawing: string, name: string, quantity: int, note: ?string, spots: list<array{0: float, 1: float}>}>
     */
    private function sheet(?string $file): array
    {
        return null === $file ? [] : json_decode((string) file_get_contents($this->sheetDir . $file), true, 16, \JSON_THROW_ON_ERROR);
    }

    private function product(?string $code): ?Product
    {
        return null === $code ? null : $this->entityManager->getRepository(Product::class)->findOneBy(['code' => $code]);
    }

    /**
     * Pozycja: [numer, x, y (wspolrzedne odnosnika na rysunku 1000x640), nazwa, nr OEM, ilosc w zespole, kod produktu albo null].
     *
     * @return list<array<string, mixed>>
     */
    private function machines(): array
    {
        $pump = static fn (string $prefix, ?string $bearing, ?string $seal): array => [
            [1, 90, 70, 'Koło pasowe pompy wody', $prefix . '-1307052', 1, null],
            [2, 175, 500, 'Nakrętka koła pasowego M16x1,5', $prefix . '-1307060', 1, null],
            [3, 220, 70, 'Podkładka', $prefix . '-1307061', 1, null],
            [4, 290, 500, 'Łożysko kulkowe 6206 2RS', '6206-2RS', 1, $bearing],
            [5, 362, 70, 'Tuleja dystansowa łożysk', $prefix . '-1307035', 1, null],
            [6, 440, 500, 'Łożysko kulkowe 6304 2RS', '6304-2RS', 1, null],
            [7, 580, 70, 'Korpus pompy wody', $prefix . '-1307015', 1, null],
            [8, 740, 500, 'Uszczelniacz wałka pompy', $prefix . '-1307040', 1, $seal],
            [9, 810, 70, 'Wirnik pompy wody', $prefix . '-1307030', 1, null],
            [10, 880, 520, 'Uszczelka korpusu pompy', $prefix . '-1307020', 1, null],
            [11, 958, 70, 'Śruba M8x25', 'M8x25-8.8', 6, null],
            [12, 680, 560, 'Wałek pompy z wpustem', $prefix . '-1307025', 1, null],
            [13, 590, 470, 'Króciec odpływowy z uszczelką', $prefix . '-1307070', 1, null],
        ];

        $cylinder = static fn (string $prefix): array => [
            [1, 70, 520, 'Sworzeń z zawleczką Ø25', $prefix . '-01', 2, null],
            [2, 300, 520, 'Cylinder z uchem (rura)', $prefix . '-02', 1, null],
            [3, 585, 70, 'Pierścień uszczelniający tłoka', $prefix . '-03', 1, null],
            [4, 638, 520, 'Tłok Ø50', $prefix . '-04', 1, null],
            [5, 880, 520, 'Tłoczysko Ø32 z uchem', $prefix . '-05', 1, null],
            [6, 781, 70, 'Głowica prowadząca', $prefix . '-06', 1, null],
            [7, 845, 70, 'Zgarniacz tłoczyska', $prefix . '-07', 1, null],
            [8, 700, 520, 'O-ring głowicy 42x4', 'OR-42x4', 1, null],
            [9, 374, 70, 'Szybkozłącze ISO-A 1/2" (wtyczka)', 'ISO-A-12-M', 1, 'DEMO-015'],
            [10, 600, 70, 'Wąż hydrauliczny 2SN DN10 1000 mm', '2SN-DN10-1000', 1, 'DEMO-004'],
        ];

        $oilFilter = static fn (string $prefix, ?string $filter): array => [
            [1, 130, 92, 'Głowica filtra oleju', $prefix . '-1012010', 1, null],
            [2, 130, 170, 'Króciec gwintowany filtra', $prefix . '-1012020', 1, null],
            [3, 130, 222, 'Uszczelka filtra', $prefix . '-1012030', 1, null],
            [4, 130, 400, 'Filtr oleju silnika', $prefix . '-1012005', 1, $filter],
            [5, 600, 40, 'Przewód olejowy do chłodnicy', $prefix . '-1013050', 1, null],
            [6, 800, 238, 'Czujnik ciśnienia oleju', 'MM-358', 1, null],
            [7, 604, 562, 'Korek spustowy oleju M22x1,5', $prefix . '-1009090', 1, null],
            [8, 800, 452, 'Podkładka miedziana korka 22x27', 'CU-22x27', 1, null],
            [9, 870, 336, 'Śruba mocująca głowicy M10x60', 'M10x60-8.8', 2, null],
        ];

        return [
            [
                'name' => 'Kosiarka dyskowa KD 2620',
                'slug' => 'kosiarka-dyskowa-kd-2620',
                'brand' => 'Sipma',
                'badge' => 'KD 2620',
                'type' => CatalogMachine::TYPE_MACHINE,
                'subtitle' => 'Od numeru seryjnego 041200008',
                'description' => 'Wersja pokazowa. Rysunek jest opracowaniem własnym; numery i nazwy według katalogu części producenta (wydanie II 2022). Sklep nie jest przedstawicielem producenta.',
                'assemblies' => [
                    ['name' => 'Zawieszenie kpl', 'slug' => 'zawieszenie', 'group' => '2', 'drawing' => '0133-030-500.20', 'diagram' => 'kosiarka-zawieszenie.svg', 'sheet' => 'kosiarka-zawieszenie.json'],
                ],
            ],
            [
                'name' => 'MTZ-80 / MTZ-82',
                'slug' => 'mtz-80-82',
                'brand' => 'Belarus',
                'badge' => 'MTZ',
                'type' => CatalogMachine::TYPE_TRACTOR,
                'subtitle' => 'Silnik D-240 / D-243 · napęd 4x2 i 4x4',
                'description' => 'Katalog pokazowy. Rysunki są schematyczne – numery OEM i dane do uzupełnienia z katalogu producenta.',
                'assemblies' => [
                    ['name' => 'Pompa wody', 'slug' => 'pompa-wody', 'group' => '13', 'diagram' => 'pompa-wodna.svg', 'complete' => 'DEMO-001', 'positions' => $pump('240', 'DEMO-006', 'DEMO-013')],
                    ['name' => 'Układ smarowania – filtr oleju', 'slug' => 'filtr-oleju', 'group' => '10', 'diagram' => 'filtr-oleju.svg', 'positions' => $oilFilter('240', null)],
                    ['name' => 'Siłownik hydrauliczny podnośnika', 'slug' => 'silownik-podnosnika', 'group' => '46', 'diagram' => 'silownik.svg', 'complete' => 'DEMO-003', 'note' => 'Sprawdź średnicę tłoka i skok przed zamówieniem.', 'positions' => $cylinder('S50')],
                ],
            ],
            [
                'name' => 'Ursus C-360',
                'slug' => 'ursus-c-360',
                'brand' => 'Ursus',
                'badge' => 'C-360',
                'type' => CatalogMachine::TYPE_TRACTOR,
                'subtitle' => 'Silnik S-4003 · także C-360-3P',
                'description' => 'Katalog pokazowy. Rysunki są schematyczne – numery i dane do uzupełnienia.',
                'assemblies' => [
                    ['name' => 'Układ smarowania – filtr oleju', 'slug' => 'filtr-oleju', 'group' => '01', 'diagram' => 'filtr-oleju.svg', 'positions' => $oilFilter('46', 'DEMO-002')],
                    ['name' => 'Pompa wody', 'slug' => 'pompa-wody', 'group' => '05', 'diagram' => 'pompa-wodna.svg', 'positions' => $pump('46', 'DEMO-006', null)],
                ],
            ],
            [
                'name' => 'Zetor 5211–7745',
                'slug' => 'zetor-5211-7745',
                'brand' => 'Zetor',
                'badge' => 'Zetor',
                'type' => CatalogMachine::TYPE_TRACTOR,
                'subtitle' => 'Seria UR I',
                'description' => null,
                'assemblies' => [],
            ],
            [
                'name' => 'Prasa Sipma Z-224',
                'slug' => 'prasa-z-224',
                'brand' => 'Sipma',
                'badge' => 'Z-224',
                'type' => CatalogMachine::TYPE_MACHINE,
                'subtitle' => 'Prasa kostkująca',
                'description' => null,
                'assemblies' => [],
            ],
        ];
    }
}
