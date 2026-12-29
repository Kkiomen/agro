<?php

declare(strict_types=1);

namespace App\Twig;

use App\Entity\Catalog\CatalogMachine;
use App\Entity\Catalog\CatalogPosition;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Core\Model\ProductInterface;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

final class CatalogExtension extends AbstractExtension
{
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire('%kernel.project_dir%/public')]
        private readonly string $publicDir,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('agrosello_catalog_positions', $this->positionsForProduct(...)),
            new TwigFunction('agrosello_inline_diagram', $this->inlineDiagram(...), ['is_safe' => ['html']]),
            new TwigFunction('agrosello_catalog_machines', $this->machinesWithAssemblies(...)),
        ];
    }

    /**
     * Tresc naszego rysunku SVG do osadzenia na stronie (podswietlanie czesci). Pliki wgrane w panelu
     * nigdy nie sa osadzane - zwracamy null i szablon pokazuje je jako zwykly obraz.
     */
    public function inlineDiagram(string $path): ?string
    {
        if (1 !== preg_match('#^media/catalog/demo/[a-z0-9-]+\.svg$#', $path)) {
            return null;
        }
        $svg = @file_get_contents($this->publicDir . '/' . $path);
        if (false === $svg || !str_contains($svg, 'class="cat-svg"')) {
            return null;
        }

        return preg_replace('#<title>.*?</title>#s', '', $svg);
    }

    /**
     * Maszyny, ktore maja juz co najmniej jeden zespol (do zapowiedzi na stronie glownej).
     *
     * @return list<CatalogMachine>
     */
    public function machinesWithAssemblies(int $limit = 4): array
    {
        return $this->entityManager->createQueryBuilder()
            ->select('DISTINCT m')
            ->from(CatalogMachine::class, 'm')
            ->join('m.assemblies', 'a', 'WITH', 'a.enabled = true')
            ->where('m.enabled = true')
            ->orderBy('m.position', 'ASC')
            ->setMaxResults($limit)
            ->getQuery()
            ->getResult();
    }

    /**
     * Miejsca w katalogach, w ktorych wystepuje produkt (do strony produktu).
     *
     * @return list<CatalogPosition>
     */
    public function positionsForProduct(?ProductInterface $product, int $limit = 8): array
    {
        if (null === $product?->getId()) {
            return [];
        }

        return $this->entityManager->createQueryBuilder()
            ->select('p', 'a', 'm')
            ->from(CatalogPosition::class, 'p')
            ->join('p.assembly', 'a')
            ->join('a.machine', 'm')
            ->where('p.product = :product')
            ->andWhere('a.enabled = true')
            ->andWhere('m.enabled = true')
            ->setParameter('product', $product)
            ->orderBy('m.position', 'ASC')
            ->addOrderBy('a.position', 'ASC')
            ->setMaxResults($limit)
            ->getQuery()
            ->getResult();
    }
}
