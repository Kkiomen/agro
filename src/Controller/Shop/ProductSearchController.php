<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Fitment\MachineVariant;
use App\Entity\Product\Product;
use App\Shop\Garage;
use App\Shop\PartSearch;
use Doctrine\ORM\EntityManagerInterface;
use Liip\ImagineBundle\Imagine\Cache\CacheManager;
use Pagerfanta\Adapter\ArrayAdapter;
use Pagerfanta\Pagerfanta;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Core\Calculator\ProductVariantPricesCalculatorInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/** Wyszukiwarka calego sklepu i podpowiedzi podczas pisania. */
#[Route('/{_locale}/szukaj', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class ProductSearchController extends AbstractController
{
    private const PER_PAGE = 24;
    private const MIN_QUERY_LENGTH = 2;
    private const SUGGESTIONS = 6;

    public function __construct(private readonly PartSearch $search, private readonly EntityManagerInterface $entityManager)
    {
    }

    #[Route('', name: 'app_shop_product_search', methods: ['GET'])]
    public function index(Request $request): Response
    {
        $text = mb_substr(trim((string) $request->query->get('q', '')), 0, 120);
        $machine = $this->machine($request);
        $result = mb_strlen($text) >= self::MIN_QUERY_LENGTH ? $this->search->search($text, $machine) : null;

        $products = null;
        if (null !== $result) {
            $products = new Pagerfanta(new ArrayAdapter($result['products']));
            $products->setMaxPerPage(self::PER_PAGE);
            $products->setCurrentPage(min(max(1, $request->query->getInt('page', 1)), $products->getNbPages()));
        }

        return $this->render('shop/search/index.html.twig', [
            'query' => $text,
            'products' => $products,
            'variants' => $result['query']->variants ?? [],
            'relaxed' => $result['relaxed'] ?? false,
            'universal' => $result['universal'] ?? false,
            'machine' => $machine,
            'min_query_length' => self::MIN_QUERY_LENGTH,
        ]);
    }

    private function machine(Request $request): ?MachineVariant
    {
        $slug = (string) $request->query->get('maszyna', '');

        return '' !== $slug ? $this->entityManager->getRepository(MachineVariant::class)->findOneBy(['slug' => $slug]) : null;
    }

    #[Route('/podpowiedzi', name: 'app_shop_product_suggest', methods: ['GET'])]
    public function suggest(Request $request, Garage $garage, ChannelContextInterface $channel, ProductVariantPricesCalculatorInterface $prices, CacheManager $images): JsonResponse
    {
        $text = mb_substr(trim((string) $request->query->get('q', '')), 0, 120);
        if (mb_strlen($text) < self::MIN_QUERY_LENGTH) {
            return new JsonResponse(['machines' => [], 'products' => [], 'total' => 0]);
        }
        $machine = $this->machine($request);
        $result = $this->search->search($text, $machine);
        if (null !== $machine && ($result['relaxed'] || [] === $result['products'])) {
            // Klient szuka do konkretnej maszyny: nie podsuwamy czesci od innych.
            return new JsonResponse(['machines' => [], 'products' => [], 'total' => 0, 'message' => sprintf('Nie mamy potwierdzonej takiej części do: %s.', $machine->getFullName())]);
        }

        return new JsonResponse([
            'machines' => array_map(fn (MachineVariant $v): array => [
                'name' => $v->getFullName(),
                'engine' => $v->getEngine()?->getFullName(),
                'image' => 'none' !== $v->getColor() ? $request->getBasePath() . '/images/machines/' . $v->getColor() . '.webp' : null,
                'url' => $this->generateUrl('app_shop_finder_machine', ['slug' => $v->getSlug()]),
            ], null !== $machine ? [] : array_slice($result['query']->variants, 0, 3)),
            'products' => array_map(function (Product $p) use ($garage, $channel, $prices, $images): array {
                $variant = $p->getEnabledVariants()->first();
                $image = $p->getImages()->first();

                return [
                    'name' => $p->getName(),
                    'price' => $variant instanceof ProductVariantInterface ? number_format($prices->calculate($variant, ['channel' => $channel->getChannel()]) / 100, 2, ',', ' ') . ' zł' : null,
                    'image' => $image ? $images->getBrowserPath((string) $image->getPath(), 'sylius_shop_product_small_thumbnail') : null,
                    'fit' => $garage->fit($p)?->state,
                    'url' => $this->generateUrl('sylius_shop_product_show', ['slug' => $p->getSlug()]),
                ];
            }, array_slice($result['products'], 0, self::SUGGESTIONS)),
            'total' => count($result['products']),
        ]);
    }
}
