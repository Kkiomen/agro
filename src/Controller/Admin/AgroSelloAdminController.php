<?php

declare(strict_types=1);

namespace App\Controller\Admin;

use App\Entity\Catalog\CatalogMachine;
use App\Entity\Customer\Customer;
use App\Entity\Product\Product;
use App\Entity\Shop\PartInquiry;
use App\Entity\Shop\ProductQuestion;
use App\Entity\Shop\ServiceKit;
use App\Entity\Shop\ServiceKitItem;
use App\Entity\Shop\StockAlert;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\BinaryFileResponse;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpFoundation\ResponseHeaderBag;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Mailer\MailerInterface;
use Symfony\Component\Mime\Email;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Security\Http\Attribute\IsGranted;
use Symfony\Component\String\Slugger\AsciiSlugger;

/** Panel admina AgroSello: zapytania o czesci, pytania o produkty, alerty dostepnosci, zestawy serwisowe, wnioski B2B. */
#[Route('/%sylius_admin.path_name%/agrosello')]
#[IsGranted('ROLE_ADMINISTRATION_ACCESS')]
final class AgroSelloAdminController extends AbstractController
{
    private const CSRF = 'agrosello_admin';

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly MailerInterface $mailer,
        #[Autowire('%kernel.project_dir%/var/inquiries')]
        private readonly string $inquiryDir,
    ) {
    }

    // ---------------- Zapytania o czesci ----------------

    #[Route('/zapytania', name: 'app_admin_inquiries', methods: ['GET'])]
    public function inquiries(Request $request): Response
    {
        $status = (string) $request->query->get('status', PartInquiry::STATUS_NEW);
        $criteria = isset(PartInquiry::STATUSES[$status]) ? ['status' => $status] : [];

        return $this->render('admin/agrosello/inquiries.html.twig', [
            'inquiries' => $this->entityManager->getRepository(PartInquiry::class)->findBy($criteria, ['createdAt' => 'DESC'], 200),
            'status' => $status,
            'statuses' => PartInquiry::STATUSES,
            'counts' => $this->countBy(PartInquiry::class, 'status'),
        ]);
    }

    #[Route('/zapytania/{id}', name: 'app_admin_inquiry', requirements: ['id' => '\d+'], methods: ['GET', 'POST'])]
    public function inquiry(Request $request, int $id): Response
    {
        $inquiry = $this->entityManager->find(PartInquiry::class, $id) ?? throw new NotFoundHttpException();
        if ($request->isMethod('POST')) {
            $this->checkCsrf($request);
            $inquiry->setStatus((string) $request->request->get('status'));
            $inquiry->setStaffNote(trim((string) $request->request->get('staff_note')) ?: null);
            $this->entityManager->flush();
            $this->addFlash('success', 'Zapisano.');

            return $this->redirectToRoute('app_admin_inquiry', ['id' => $id]);
        }

        return $this->render('admin/agrosello/inquiry.html.twig', ['inquiry' => $inquiry, 'statuses' => PartInquiry::STATUSES, 'csrf_id' => self::CSRF]);
    }

    #[Route('/zapytania/{id}/zdjecie/{index}', name: 'app_admin_inquiry_photo', requirements: ['id' => '\d+', 'index' => '\d+'], methods: ['GET'])]
    public function inquiryPhoto(int $id, int $index): BinaryFileResponse
    {
        $inquiry = $this->entityManager->find(PartInquiry::class, $id) ?? throw new NotFoundHttpException();
        $relative = $inquiry->getPhotos()[$index] ?? throw new NotFoundHttpException();
        $path = realpath($this->inquiryDir . '/' . $relative);
        $base = realpath($this->inquiryDir);
        if (false === $path || false === $base || !str_starts_with($path, $base . DIRECTORY_SEPARATOR)) {
            throw new NotFoundHttpException();
        }
        $response = new BinaryFileResponse($path);
        $response->setContentDisposition(ResponseHeaderBag::DISPOSITION_INLINE, sprintf('zapytanie-%d-%d.%s', $id, $index + 1, pathinfo($path, PATHINFO_EXTENSION)));
        $response->headers->set('X-Content-Type-Options', 'nosniff');
        $response->setPrivate();

        return $response;
    }

    // ---------------- Pytania o produkty ----------------

    #[Route('/pytania', name: 'app_admin_questions', methods: ['GET'])]
    public function questions(Request $request): Response
    {
        $filter = (string) $request->query->get('filtr', 'bez-odpowiedzi');
        $qb = $this->entityManager->createQueryBuilder()->select('q')->from(ProductQuestion::class, 'q')->orderBy('q.createdAt', 'DESC')->setMaxResults(200);
        if ('bez-odpowiedzi' === $filter) {
            $qb->where('q.answer IS NULL');
        }

        return $this->render('admin/agrosello/questions.html.twig', ['questions' => $qb->getQuery()->getResult(), 'filter' => $filter, 'csrf_id' => self::CSRF]);
    }

    #[Route('/pytania/{id}', name: 'app_admin_question_answer', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function answerQuestion(Request $request, int $id): RedirectResponse
    {
        $this->checkCsrf($request);
        $question = $this->entityManager->find(ProductQuestion::class, $id) ?? throw new NotFoundHttpException();
        if ('delete' === $request->request->get('action')) {
            $this->entityManager->remove($question);
            $this->entityManager->flush();
            $this->addFlash('success', 'Usunięto pytanie.');

            return $this->redirectToRoute('app_admin_questions');
        }

        $hadAnswer = null !== $question->getAnswer();
        $question->setAnswer((string) $request->request->get('answer'), $request->request->getBoolean('publish'));
        $this->entityManager->flush();

        if (!$hadAnswer && null !== $question->getAnswer() && $request->request->getBoolean('notify')) {
            try {
                $this->mailer->send((new Email())->to($question->getEmail())
                    ->subject('Odpowiedź na pytanie o: ' . $question->getProduct()->getName())
                    ->text(sprintf("Dzień dobry %s,\n\nTwoje pytanie:\n%s\n\nNasza odpowiedź:\n%s\n\nZespół AgroSello", $question->getAuthorName(), $question->getQuestion(), $question->getAnswer())));
                $this->addFlash('success', 'Zapisano odpowiedź i wysłano e-mail do klienta.');
            } catch (\Throwable) {
                $this->addFlash('warning', 'Zapisano odpowiedź, ale nie udało się wysłać e-maila (sprawdź konfigurację poczty).');
            }
        } else {
            $this->addFlash('success', 'Zapisano odpowiedź.');
        }

        return $this->redirectToRoute('app_admin_questions');
    }

    // ---------------- Alerty dostepnosci ----------------

    #[Route('/powiadomienia', name: 'app_admin_stock_alerts', methods: ['GET'])]
    public function stockAlerts(): Response
    {
        $rows = $this->entityManager->createQueryBuilder()
            ->select('IDENTITY(a.product) AS productId', 'COUNT(a.id) AS waiting', 'MIN(a.createdAt) AS since')
            ->from(StockAlert::class, 'a')->where('a.notifiedAt IS NULL')
            ->groupBy('a.product')->orderBy('waiting', 'DESC')->setMaxResults(200)
            ->getQuery()->getArrayResult();
        foreach ($rows as &$row) {
            $row['product'] = $this->entityManager->find(Product::class, (int) $row['productId']);
        }

        return $this->render('admin/agrosello/stock_alerts.html.twig', ['rows' => $rows]);
    }

    // ---------------- Wnioski o konto firmowe ----------------

    #[Route('/wnioski-b2b', name: 'app_admin_b2b_requests', methods: ['GET'])]
    public function b2bRequests(): Response
    {
        $customers = $this->entityManager->createQueryBuilder()->select('c')->from(Customer::class, 'c')
            ->where('c.b2bRequestedAt IS NOT NULL')->orderBy('c.b2bRequestedAt', 'DESC')->setMaxResults(200)
            ->getQuery()->getResult();

        return $this->render('admin/agrosello/b2b_requests.html.twig', ['customers' => $customers]);
    }

    // ---------------- Zestawy serwisowe ----------------

    #[Route('/zestawy', name: 'app_admin_kits', methods: ['GET'])]
    public function kits(): Response
    {
        return $this->render('admin/agrosello/kits.html.twig', ['kits' => $this->entityManager->getRepository(ServiceKit::class)->findBy([], ['position' => 'ASC', 'name' => 'ASC'])]);
    }

    #[Route('/zestawy/nowy', name: 'app_admin_kit_create', methods: ['GET', 'POST'])]
    #[Route('/zestawy/{id}', name: 'app_admin_kit_update', requirements: ['id' => '\d+'], methods: ['GET', 'POST'])]
    public function kit(Request $request, ?int $id = null): Response
    {
        $kit = null !== $id ? ($this->entityManager->find(ServiceKit::class, $id) ?? throw new NotFoundHttpException()) : null;
        $errors = [];
        $itemsText = $kit ? implode("\n", array_map(static fn (ServiceKitItem $i): string => $i->getProduct()->getCode() . ' ' . $i->getQuantity(), $kit->getItems()->toArray())) : '';

        if ($request->isMethod('POST')) {
            $this->checkCsrf($request);
            if ('delete' === $request->request->get('action') && null !== $kit) {
                $this->entityManager->remove($kit);
                $this->entityManager->flush();
                $this->addFlash('success', 'Usunięto zestaw.');

                return $this->redirectToRoute('app_admin_kits');
            }

            $name = trim((string) $request->request->get('name'));
            $itemsText = (string) $request->request->get('items');
            $slug = (new AsciiSlugger('pl'))->slug(mb_strtolower(trim((string) $request->request->get('slug')) ?: $name))->toString();
            if ('' === $name) { $errors[] = 'Podaj nazwę zestawu.'; }
            $other = $this->entityManager->getRepository(ServiceKit::class)->findOneBy(['slug' => $slug]);
            if (null !== $other && $other !== $kit) { $errors[] = sprintf('Adres „%s” jest zajęty.', $slug); }

            $items = [];
            foreach (preg_split('/\R/', $itemsText) ?: [] as $line) {
                $line = trim($line);
                if ('' === $line) { continue; }
                if (1 !== preg_match('/^(\S+)(?:[\s;,]+(\d{1,4}))?$/', $line, $m)) { $errors[] = sprintf('Nie rozumiem linii „%s” (format: KOD ilość).', $line); continue; }
                $product = $this->entityManager->getRepository(Product::class)->findOneBy(['code' => $m[1]]);
                if (null === $product) { $errors[] = sprintf('Brak produktu o kodzie „%s”.', $m[1]); continue; }
                $items[] = [$product, max(1, (int) ($m[2] ?? 1))];
            }
            if ([] === $items) { $errors[] = 'Dodaj co najmniej jedną część.'; }

            if ([] === $errors) {
                $kit ??= new ServiceKit($name, $slug);
                $kit->setName($name);
                $kit->setSlug($slug);
                $kit->setDescription(trim((string) $request->request->get('description')) ?: null);
                $kit->setInterval(trim((string) $request->request->get('interval')) ?: null);
                $kit->setDiscountPercent((float) str_replace(',', '.', (string) $request->request->get('discount')));
                $kit->setPosition($request->request->getInt('position'));
                $kit->setEnabled($request->request->getBoolean('enabled'));
                $machineId = $request->request->getInt('machine');
                $kit->setMachine($machineId > 0 ? $this->entityManager->find(CatalogMachine::class, $machineId) : null);
                foreach ($kit->getItems()->toArray() as $old) { $kit->removeItem($old); }
                $this->entityManager->persist($kit);
                $this->entityManager->flush();
                foreach ($items as [$product, $quantity]) { $kit->addItem(new ServiceKitItem($product, $quantity)); }
                $this->entityManager->flush();
                $this->addFlash('success', 'Zapisano zestaw.');

                return $this->redirectToRoute('app_admin_kit_update', ['id' => $kit->getId()]);
            }
        }

        return $this->render('admin/agrosello/kit_form.html.twig', [
            'kit' => $kit,
            'items_text' => $itemsText,
            'errors' => $errors,
            'form' => $request->request->all(),
            'machines' => $this->entityManager->getRepository(CatalogMachine::class)->findBy([], ['brand' => 'ASC', 'name' => 'ASC']),
            'csrf_id' => self::CSRF,
        ]);
    }

    /** @return array<string, int> */
    private function countBy(string $class, string $field): array
    {
        $rows = $this->entityManager->createQueryBuilder()->select(sprintf('e.%s AS k', $field), 'COUNT(e.id) AS n')->from($class, 'e')->groupBy('e.' . $field)->getQuery()->getArrayResult();

        return array_column($rows, 'n', 'k');
    }

    private function checkCsrf(Request $request): void
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Nieprawidłowy token CSRF.');
        }
    }
}
