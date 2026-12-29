<?php

declare(strict_types=1);

namespace App\Controller\Admin;

use App\Entity\Fitment\Engine;
use App\Entity\Fitment\Fitment;
use App\Entity\Fitment\MachineVariant;
use App\Entity\Fitment\SimilarPart;
use App\Entity\Product\Product;
use App\Entity\User\AdminUser;
use App\Fitment\FitmentFinder;
use App\Fitment\PartPlace;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Security\Http\Attribute\IsGranted;

/** Panel specjalisty: potwierdza lub odrzuca dopasowania i wskazuje czesci podobne. */
#[Route('/%sylius_admin.path_name%/agrosello/dopasowania')]
#[IsGranted('ROLE_ADMINISTRATION_ACCESS')]
final class FitmentAdminController extends AbstractController
{
    private const CSRF = 'agrosello_fitment';

    public function __construct(private readonly EntityManagerInterface $entityManager, private readonly FitmentFinder $finder)
    {
    }

    #[Route('', name: 'app_admin_fitments', methods: ['GET'])]
    public function index(Request $request): Response
    {
        $status = (string) $request->query->get('status', Fitment::STATUS_PROPOSED);
        $status = isset(Fitment::STATUSES[$status]) ? $status : Fitment::STATUS_PROPOSED;
        $machine = (string) $request->query->get('maszyna', '');
        $variant = '' !== $machine ? $this->entityManager->getRepository(MachineVariant::class)->findOneBy(['slug' => $machine]) : null;

        $fitments = $this->entityManager->getRepository(Fitment::class)->findBy(['status' => $status], ['id' => 'ASC']);
        if (null !== $variant) {
            $fitments = array_values(array_filter($fitments, static fn (Fitment $f): bool => !$f->isUniversal() && $f->covers($variant)));
        }

        $counts = $this->entityManager->createQueryBuilder()->select('f.status AS k', 'COUNT(f.id) AS n')->from(Fitment::class, 'f')->groupBy('f.status')->getQuery()->getArrayResult();

        return $this->render('admin/fitment/index.html.twig', [
            'fitments' => $fitments,
            'status' => $status,
            'statuses' => Fitment::STATUSES,
            'counts' => array_column($counts, 'n', 'k'),
            'variants' => $this->finder->variants(),
            'machine' => $variant,
            'csrf_id' => self::CSRF,
        ]);
    }

    #[Route('/{id}/decyzja', name: 'app_admin_fitment_decide', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function decide(Request $request, int $id): RedirectResponse
    {
        $this->checkCsrf($request);
        $fitment = $this->entityManager->find(Fitment::class, $id) ?? throw new NotFoundHttpException();
        $status = (string) $request->request->get('status');
        if (!isset(Fitment::STATUSES[$status])) {
            throw $this->createNotFoundException('Nieznana decyzja.');
        }
        if ($request->request->has('note')) {
            $fitment->setNote((string) $request->request->get('note'));
        }
        $fitment->decide($status, $this->expert());
        $this->entityManager->flush();
        $this->addFlash('success', sprintf('%s → %s: %s.', $fitment->getProduct()->getName(), $fitment->getTargetLabel(), mb_strtolower($fitment->getStatusLabel())));

        if ('produkt' === $request->request->get('powrot')) {
            return $this->redirectToRoute('app_admin_fitment_product', ['id' => $fitment->getProduct()->getId()]);
        }

        return $this->redirectToRoute('app_admin_fitments', array_filter(['status' => $request->request->get('lista'), 'maszyna' => $request->request->get('maszyna')]));
    }

    #[Route('/produkt/{id}', name: 'app_admin_fitment_product', requirements: ['id' => '\d+'], methods: ['GET'])]
    public function product(int $id): Response
    {
        $product = $this->findProduct($id);

        return $this->render('admin/fitment/product.html.twig', [
            'product' => $product,
            'fitments' => $this->finder->fitmentsOf($product),
            'similar' => $this->entityManager->getRepository(SimilarPart::class)->findBy(['product' => $product], ['id' => 'ASC']),
            'variants' => $this->finder->variants(),
            'engines' => $this->entityManager->getRepository(Engine::class)->findBy([], ['brand' => 'ASC', 'code' => 'ASC']),
            'places' => PartPlace::cases(),
            'products' => $this->entityManager->getRepository(Product::class)->findBy(['enabled' => true], ['code' => 'ASC']),
            'csrf_id' => self::CSRF,
        ]);
    }

    #[Route('/produkt/{id}/dodaj', name: 'app_admin_fitment_add', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function add(Request $request, int $id): RedirectResponse
    {
        $this->checkCsrf($request);
        $product = $this->findProduct($id);
        $back = $this->redirectToRoute('app_admin_fitment_product', ['id' => $id]);

        [$kind, $targetId] = explode(':', (string) $request->request->get('target')) + [1 => '0'];
        $variant = 'v' === $kind ? $this->entityManager->find(MachineVariant::class, (int) $targetId) : null;
        $engine = 'e' === $kind ? $this->entityManager->find(Engine::class, (int) $targetId) : null;
        $place = PartPlace::tryFrom((string) $request->request->get('place'));
        if (null === $place || (null === $variant && null === $engine && 'u' !== $kind)) {
            $this->addFlash('error', 'Wybierz maszynę lub silnik oraz rodzaj części.');

            return $back;
        }
        foreach ($this->finder->fitmentsOf($product) as $existing) {
            if ($existing->getVariant() === $variant && $existing->getEngine() === $engine) {
                $this->addFlash('error', sprintf('%s jest już na liście – zmień decyzję przy istniejącym wpisie.', $existing->getTargetLabel()));

                return $back;
            }
        }
        $from = (int) $request->request->get('year_from') ?: null;
        $to = (int) $request->request->get('year_to') ?: null;
        if (null !== $from && null !== $to && $from > $to) {
            $this->addFlash('error', 'Rok „od” nie może być późniejszy niż „do”.');

            return $back;
        }

        $fitment = new Fitment($product, $variant, $engine, $place);
        $fitment->setYears($from, $to);
        $fitment->setNote((string) $request->request->get('note'));
        $fitment->setSource('Dodane ręcznie');
        $fitment->decide(Fitment::STATUS_REJECTED === $request->request->get('status') ? Fitment::STATUS_REJECTED : Fitment::STATUS_CONFIRMED, $this->expert());
        $this->entityManager->persist($fitment);
        $this->entityManager->flush();
        $this->addFlash('success', 'Zapisano: ' . $fitment->getTargetLabel() . '.');

        return $back;
    }

    #[Route('/produkt/{id}/podobna', name: 'app_admin_similar_add', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function addSimilar(Request $request, int $id): RedirectResponse
    {
        $this->checkCsrf($request);
        $product = $this->findProduct($id);
        $similar = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => trim((string) $request->request->get('code'))]);
        $difference = trim((string) $request->request->get('difference'));
        $error = match (true) {
            null === $similar => 'Nie ma produktu o tym kodzie.',
            $similar === $product => 'Część nie może być podobna do samej siebie.',
            '' === $difference => 'Napisz, czym się różni – klient zobaczy to przy części.',
            null !== $this->entityManager->getRepository(SimilarPart::class)->findOneBy(['product' => $product, 'similar' => $similar]) => 'Ta część jest już na liście podobnych.',
            default => null,
        };
        if (null !== $error) {
            $this->addFlash('error', $error);
        } else {
            $this->entityManager->persist(new SimilarPart($product, $similar, $difference, $this->expert()));
            $this->entityManager->flush();
            $this->addFlash('success', 'Dodano część podobną.');
        }

        return $this->redirectToRoute('app_admin_fitment_product', ['id' => $id]);
    }

    #[Route('/podobna/{id}/usun', name: 'app_admin_similar_remove', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function removeSimilar(Request $request, int $id): RedirectResponse
    {
        $this->checkCsrf($request);
        $similar = $this->entityManager->find(SimilarPart::class, $id) ?? throw new NotFoundHttpException();
        $productId = $similar->getProduct()->getId();
        $this->entityManager->remove($similar);
        $this->entityManager->flush();
        $this->addFlash('success', 'Usunięto z listy podobnych.');

        return $this->redirectToRoute('app_admin_fitment_product', ['id' => $productId]);
    }

    private function findProduct(int $id): Product
    {
        return $this->entityManager->find(Product::class, $id) ?? throw new NotFoundHttpException();
    }

    private function expert(): string
    {
        $user = $this->getUser();
        $name = $user instanceof AdminUser ? trim($user->getFirstName() . ' ' . $user->getLastName()) : '';

        return '' !== $name ? $name : ($user?->getUserIdentifier() ?? 'Specjalista');
    }

    private function checkCsrf(Request $request): void
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Nieprawidłowy token CSRF.');
        }
    }
}
