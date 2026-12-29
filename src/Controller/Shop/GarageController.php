<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Fitment\MachineVariant;
use App\Fitment\FitmentFinder;
use App\Shop\Garage;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/** "Moje maszyny" - lista maszyn klienta, dodawanie, wybor aktywnej i czesci pasujace do maszyny. */
#[Route('/{_locale}/moje-maszyny', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class GarageController extends AbstractController
{
    private const CSRF = 'agrosello_garage';

    public function __construct(private readonly Garage $garage, private readonly FitmentFinder $finder, private readonly EntityManagerInterface $entityManager)
    {
    }

    #[Route('', name: 'app_shop_garage', methods: ['GET'])]
    public function index(Request $request): Response
    {
        $active = $this->garage->active();

        return $this->render('shop/garage/index.html.twig', [
            'machines' => $this->garage->machines(),
            'active' => $active,
            'products' => null !== $active && null !== $active['variant'] ? $this->finder->productsFor($active['variant'], $active['year']) : [],
            'is_guest' => $this->garage->isGuest(),
            'csrf_id' => self::CSRF,
        ]);
    }

    #[Route('/dodaj', name: 'app_shop_garage_add', methods: ['POST'])]
    public function add(Request $request): RedirectResponse
    {
        $this->checkCsrf($request);
        $slug = (string) $request->request->get('variant');
        $variant = '' !== $slug ? $this->entityManager->getRepository(MachineVariant::class)->findOneBy(['slug' => $slug]) : null;
        $name = trim((string) $request->request->get('name'));
        $year = (int) $request->request->get('year') ?: null;

        if (null === $variant && '' === $name) {
            $this->addFlash('error', 'Wybierz maszynę z listy albo wpisz jej model.');
        } else {
            $this->garage->add($name, $variant, $year, $this->nullable($request->request->get('serial')), $this->nullable($request->request->get('label')));
            $this->addFlash('success', 'Dodano maszynę. Przy częściach pokażemy, czy do niej pasują.');
        }

        return $this->back($request);
    }

    #[Route('/{key}/wybierz', name: 'app_shop_garage_select', requirements: ['key' => '[a-z0-9]{2,20}'], methods: ['POST'])]
    public function select(Request $request, string $key): RedirectResponse
    {
        $this->checkCsrf($request);
        $this->garage->setActive($key);

        return $this->back($request);
    }

    #[Route('/{key}/usun', name: 'app_shop_garage_remove', requirements: ['key' => '[a-z0-9]{2,20}'], methods: ['POST'])]
    public function remove(Request $request, string $key): RedirectResponse
    {
        $this->checkCsrf($request);
        $this->garage->remove($key);
        $this->addFlash('success', 'Usunięto maszynę.');

        return $this->redirectToRoute('app_shop_garage');
    }

    private function back(Request $request): RedirectResponse
    {
        $target = (string) $request->request->get('_target');
        // tylko sciezki w obrebie sklepu (bez przekierowan na zewnatrz)
        if (1 === preg_match('#^/[A-Za-z0-9_\-/]*$#', $target) && !str_starts_with($target, '//')) {
            return new RedirectResponse($target);
        }

        return $this->redirectToRoute('app_shop_garage');
    }

    private function checkCsrf(Request $request): void
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Sesja wygasła – odśwież stronę.');
        }
    }

    private function nullable(mixed $value): ?string
    {
        $value = trim((string) $value);

        return '' === $value ? null : $value;
    }
}
