<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Fitment\Fitment;
use App\Entity\Fitment\MachineVariant;
use App\Entity\Product\Product;
use App\Fitment\FitmentFinder;
use App\Fitment\PartSystem;
use App\Shop\Garage;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;

/** Dobor czesci krok po kroku: marka, model, silnik, uklad, czesc. */
#[Route('/{_locale}', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class FinderController extends AbstractController
{
    public const CSRF = 'agrosello_finder';

    public function __construct(
        private readonly FitmentFinder $finder,
        private readonly Garage $garage,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    #[Route('/dobierz', name: 'app_shop_finder', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('shop/finder/index.html.twig', ['tree' => $this->finder->tree()]);
    }

    /** Zapamietuje maszyne i pokazuje jej czesci. */
    #[Route('/dobierz', name: 'app_shop_finder_choose', methods: ['POST'])]
    public function choose(Request $request): RedirectResponse
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Sesja wygasła – odśwież stronę.');
        }
        $variant = $this->entityManager->getRepository(MachineVariant::class)->findOneBy(['slug' => (string) $request->request->get('variant')]);
        if (null === $variant) {
            $this->addFlash('error', 'Wybierz markę, model i silnik.');

            return $this->redirectToRoute('app_shop_finder');
        }
        $year = (int) $request->request->get('year');
        $this->garage->choose($variant, $year >= 1900 && $year <= 2100 ? $year : null);

        return $this->redirectToRoute('app_shop_finder_machine', ['slug' => $variant->getSlug()]);
    }

    #[Route('/czesci-do/{slug}', name: 'app_shop_finder_machine', methods: ['GET'])]
    public function machine(string $slug): Response
    {
        $variant = $this->variant($slug);

        return $this->render('shop/finder/machine.html.twig', $this->context($variant));
    }

    #[Route('/czesci-do/{slug}/{system}', name: 'app_shop_finder_system', methods: ['GET'])]
    public function system(string $slug, string $system): Response
    {
        $variant = $this->variant($slug);
        $current = PartSystem::tryFrom($system) ?? throw new NotFoundHttpException('Nie ma takiego układu.');
        $context = $this->context($variant);

        return $this->render('shop/finder/system.html.twig', $context + [
            'system' => $current,
            'places' => $context['parts'][$current->value] ?? [],
            'universal' => $this->universal($current),
        ]);
    }

    /** @return array<string, mixed> */
    private function context(MachineVariant $variant): array
    {
        $active = $this->garage->active();
        $isActive = null !== $active && $active['variant'] === $variant;
        $parts = $this->finder->partsFor($variant, $isActive ? $active['year'] : null);

        return [
            'variant' => $variant,
            'siblings' => array_values(array_filter($this->finder->variants(), static fn (MachineVariant $v): bool => $v !== $variant && $v->getBrand() === $variant->getBrand() && $v->getModel() === $variant->getModel())),
            'parts' => $parts,
            'counts' => array_map(static fn (array $places): int => array_sum(array_map('count', $places)), $parts),
            'systems' => array_values(array_filter(PartSystem::cases(), static fn (PartSystem $s): bool => isset($parts[$s->value]))),
            'is_active' => $isActive,
        ];
    }

    /** @return list<Product> */
    private function universal(PartSystem $system): array
    {
        $fitments = $this->entityManager->getRepository(Fitment::class)->findBy(['variant' => null, 'engine' => null, 'status' => Fitment::STATUS_CONFIRMED], ['id' => 'ASC']);
        $products = [];
        foreach ($fitments as $fitment) {
            if ($fitment->getPlace()->system() === $system && $fitment->getProduct()->isEnabled()) {
                $products[] = $fitment->getProduct();
            }
        }

        return array_slice($products, 0, 5);
    }

    private function variant(string $slug): MachineVariant
    {
        return $this->entityManager->getRepository(MachineVariant::class)->findOneBy(['slug' => $slug]) ?? throw new NotFoundHttpException('Nie znaleziono maszyny.');
    }
}
