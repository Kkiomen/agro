<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Catalog\CatalogAssembly;
use App\Entity\Catalog\CatalogMachine;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;

/** Interaktywne katalogi czesci: lista maszyn, zespoly maszyny i rysunek rozstrzelony z pozycjami. */
#[Route(
    '/{_locale}/katalog',
    requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'],
)]
final class CatalogController extends AbstractController
{
    public function __construct(private readonly EntityManagerInterface $entityManager)
    {
    }

    #[Route('', name: 'app_shop_catalog_index', methods: ['GET'])]
    public function index(): Response
    {
        $machines = $this->entityManager->getRepository(CatalogMachine::class)->findBy(['enabled' => true], ['position' => 'ASC', 'name' => 'ASC']);

        return $this->render('shop/catalog/index.html.twig', [
            'tractors' => array_values(array_filter($machines, static fn (CatalogMachine $m): bool => $m->isTractor())),
            'machines' => array_values(array_filter($machines, static fn (CatalogMachine $m): bool => !$m->isTractor())),
        ]);
    }

    #[Route('/{machineSlug}', name: 'app_shop_catalog_machine', methods: ['GET'])]
    public function machine(string $machineSlug): Response
    {
        return $this->render('shop/catalog/machine.html.twig', ['machine' => $this->findMachine($machineSlug)]);
    }

    #[Route('/{machineSlug}/{assemblySlug}', name: 'app_shop_catalog_assembly', methods: ['GET'])]
    public function assembly(string $machineSlug, string $assemblySlug): Response
    {
        $machine = $this->findMachine($machineSlug);
        $assemblies = $machine->getEnabledAssemblies();

        foreach ($assemblies as $index => $assembly) {
            if ($assembly->getSlug() === $assemblySlug) {
                return $this->render('shop/catalog/assembly.html.twig', [
                    'machine' => $machine,
                    'assembly' => $assembly,
                    'previous' => $assemblies[$index - 1] ?? null,
                    'next' => $assemblies[$index + 1] ?? null,
                ]);
            }
        }

        throw new NotFoundHttpException('Nie znaleziono zespołu w katalogu.');
    }

    private function findMachine(string $slug): CatalogMachine
    {
        $machine = $this->entityManager->getRepository(CatalogMachine::class)->findOneBy(['slug' => $slug, 'enabled' => true]);
        if (!$machine instanceof CatalogMachine) {
            throw new NotFoundHttpException('Nie znaleziono katalogu.');
        }

        return $machine;
    }
}
