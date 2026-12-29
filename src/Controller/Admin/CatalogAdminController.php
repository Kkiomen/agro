<?php

declare(strict_types=1);

namespace App\Controller\Admin;

use App\Entity\Catalog\CatalogAssembly;
use App\Entity\Catalog\CatalogMachine;
use App\Entity\Catalog\CatalogPosition;
use App\Entity\Product\Product;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\File\UploadedFile;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Security\Http\Attribute\IsGranted;
use Symfony\Component\String\Slugger\AsciiSlugger;

/** Panel admina: katalogi czesci (maszyny, zespoly, rysunki i pozycje na rysunku). */
#[Route('/%sylius_admin.path_name%/katalogi-czesci')]
#[IsGranted('ROLE_ADMINISTRATION_ACCESS')]
final class CatalogAdminController extends AbstractController
{
    private const CSRF = 'agrosello_catalog_admin';
    private const UPLOAD_DIR = 'media/catalog/uploads';
    private const MAX_UPLOAD = 10 * 1024 * 1024;
    private const ALLOWED_TYPES = ['svg' => 'image/svg+xml', 'png' => 'image/png', 'jpg' => 'image/jpeg', 'jpeg' => 'image/jpeg', 'webp' => 'image/webp'];

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire('%kernel.project_dir%/public')]
        private readonly string $publicDir,
    ) {
    }

    #[Route('', name: 'app_admin_catalog_index', methods: ['GET'])]
    public function index(): Response
    {
        return $this->render('admin/catalog/index.html.twig', [
            'machines' => $this->entityManager->getRepository(CatalogMachine::class)->findBy([], ['position' => 'ASC', 'name' => 'ASC']),
            'csrf_id' => self::CSRF,
        ]);
    }

    #[Route('/maszyna/nowa', name: 'app_admin_catalog_machine_create', methods: ['GET', 'POST'])]
    #[Route('/maszyna/{id}/edycja', name: 'app_admin_catalog_machine_update', requirements: ['id' => '\d+'], methods: ['GET', 'POST'])]
    public function machineForm(Request $request, ?int $id = null): Response
    {
        $machine = null !== $id ? $this->machine($id) : null;
        $errors = [];

        if ($request->isMethod('POST')) {
            $this->checkCsrf($request);
            $data = $request->request;
            $name = trim((string) $data->get('name'));
            $brand = trim((string) $data->get('brand'));
            $badge = trim((string) $data->get('badge'));
            $slug = $this->slug((string) ($data->get('slug') ?: $name));

            if ('' === $name) { $errors[] = 'Podaj nazwę maszyny.'; }
            if ('' === $brand) { $errors[] = 'Podaj markę.'; }
            if ('' === $badge || mb_strlen($badge) > 12) { $errors[] = 'Skrót na kafelku: 1–12 znaków (np. MTZ).'; }
            $existing = $this->entityManager->getRepository(CatalogMachine::class)->findOneBy(['slug' => $slug]);
            if (null !== $existing && $existing !== $machine) { $errors[] = sprintf('Adres „%s” jest już zajęty.', $slug); }

            if ([] === $errors) {
                $machine ??= new CatalogMachine($name, $slug, $brand, $badge);
                $machine->setName($name);
                $machine->setSlug($slug);
                $machine->setBrand($brand);
                $machine->setBadge($badge);
                $machine->setType(CatalogMachine::TYPE_MACHINE === $data->get('type') ? CatalogMachine::TYPE_MACHINE : CatalogMachine::TYPE_TRACTOR);
                $machine->setSubtitle($this->nullable($data->get('subtitle')));
                $machine->setDescription($this->nullable($data->get('description')));
                $machine->setPosition($data->getInt('position'));
                $machine->setEnabled($data->getBoolean('enabled'));
                $this->entityManager->persist($machine);
                $this->entityManager->flush();
                $this->addFlash('success', 'Zapisano maszynę.');

                return $this->redirectToRoute('app_admin_catalog_machine', ['id' => $machine->getId()]);
            }
        }

        return $this->render('admin/catalog/machine_form.html.twig', ['machine' => $machine, 'errors' => $errors, 'form' => $request->request->all(), 'csrf_id' => self::CSRF]);
    }

    #[Route('/maszyna/{id}', name: 'app_admin_catalog_machine', requirements: ['id' => '\d+'], methods: ['GET'])]
    public function machineShow(int $id): Response
    {
        return $this->render('admin/catalog/machine.html.twig', ['machine' => $this->machine($id), 'csrf_id' => self::CSRF]);
    }

    #[Route('/maszyna/{id}/usun', name: 'app_admin_catalog_machine_delete', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function machineDelete(Request $request, int $id): Response
    {
        $this->checkCsrf($request);
        $this->entityManager->remove($this->machine($id));
        $this->entityManager->flush();
        $this->addFlash('success', 'Usunięto maszynę razem z jej zespołami.');

        return $this->redirectToRoute('app_admin_catalog_index');
    }

    #[Route('/maszyna/{id}/zespol/nowy', name: 'app_admin_catalog_assembly_create', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function assemblyCreate(Request $request, int $id): Response
    {
        $this->checkCsrf($request);
        $machine = $this->machine($id);
        $name = trim((string) $request->request->get('name'));
        $file = $request->files->get('diagram');

        if ('' === $name || !$file instanceof UploadedFile) {
            $this->addFlash('error', 'Podaj nazwę zespołu i wybierz plik rysunku.');

            return $this->redirectToRoute('app_admin_catalog_machine', ['id' => $id]);
        }

        $path = $this->storeDiagram($file);
        if (null === $path) {
            return $this->redirectToRoute('app_admin_catalog_machine', ['id' => $id]);
        }

        $assembly = new CatalogAssembly($name, $this->uniqueAssemblySlug($machine, $this->slug($name)), $path);
        $assembly->setGroupNumber($this->nullable($request->request->get('group_number')));
        $assembly->setPosition($machine->getAssemblies()->count());
        $machine->addAssembly($assembly);
        $this->entityManager->flush();
        $this->addFlash('success', 'Dodano zespół. Teraz kliknij na rysunku, żeby postawić numery pozycji.');

        return $this->redirectToRoute('app_admin_catalog_assembly', ['id' => $assembly->getId()]);
    }

    #[Route('/zespol/{id}', name: 'app_admin_catalog_assembly', requirements: ['id' => '\d+'], methods: ['GET'])]
    public function assemblyEditor(int $id): Response
    {
        $assembly = $this->assembly($id);
        $positions = array_map(static fn (CatalogPosition $p): array => [
            'number' => $p->getNumber(),
            'x' => round($p->getX(), 2),
            'y' => round($p->getY(), 2),
            'name' => $p->getName(),
            'oem' => $p->getOemNumber() ?? '',
            'additional' => $p->getAdditionalNumbers() ?? '',
            'standard' => $p->getStandard() ?? '',
            'extraSpots' => $p->getExtraSpots(),
            'quantity' => $p->getQuantity(),
            'note' => $p->getNote() ?? '',
            'productCode' => $p->getProduct()?->getCode() ?? '',
            'productName' => $p->getProduct()?->getName() ?? '',
        ], $assembly->getPositions()->toArray());

        return $this->render('admin/catalog/assembly.html.twig', ['assembly' => $assembly, 'positions' => $positions, 'csrf_id' => self::CSRF]);
    }

    #[Route('/zespol/{id}/dane', name: 'app_admin_catalog_assembly_update', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function assemblyUpdate(Request $request, int $id): Response
    {
        $this->checkCsrf($request);
        $assembly = $this->assembly($id);
        $name = trim((string) $request->request->get('name'));
        if ('' !== $name) { $assembly->setName($name); }
        $slug = $this->slug((string) ($request->request->get('slug') ?: $name));
        if ($slug !== $assembly->getSlug()) { $assembly->setSlug($this->uniqueAssemblySlug($assembly->getMachine(), $slug, $assembly)); }
        $assembly->setGroupNumber($this->nullable($request->request->get('group_number')));
        $assembly->setDrawingNumber($this->nullable(mb_substr((string) $request->request->get('drawing_number'), 0, 60)));
        $assembly->setNote($this->nullable($request->request->get('note')));
        $assembly->setPosition($request->request->getInt('position'));
        $assembly->setEnabled($request->request->getBoolean('enabled'));
        $assembly->setCompleteProduct($this->productByCode((string) $request->request->get('complete_product')));

        $file = $request->files->get('diagram');
        if ($file instanceof UploadedFile && null !== ($path = $this->storeDiagram($file))) {
            $assembly->setDiagram($path);
        }

        $this->entityManager->flush();
        $this->addFlash('success', 'Zapisano dane zespołu.');

        return $this->redirectToRoute('app_admin_catalog_assembly', ['id' => $id]);
    }

    #[Route('/zespol/{id}/pozycje', name: 'app_admin_catalog_positions_save', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function positionsSave(Request $request, int $id): JsonResponse
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->headers->get('X-CSRF-Token'))) {
            return new JsonResponse(['error' => 'Sesja wygasła – odśwież stronę.'], Response::HTTP_FORBIDDEN);
        }

        $assembly = $this->assembly($id);
        $items = json_decode($request->getContent(), true);
        if (!is_array($items)) {
            return new JsonResponse(['error' => 'Nieprawidłowe dane.'], Response::HTTP_BAD_REQUEST);
        }

        $errors = [];
        $valid = [];
        foreach (array_values($items) as $index => $item) {
            $number = trim((string) ($item['number'] ?? ''));
            $name = trim((string) ($item['name'] ?? ''));
            $row = $index + 1;
            if ('' === $number || mb_strlen($number) > 10) { $errors[] = sprintf('Wiersz %d: numer 1–10 znaków.', $row); continue; }
            if ('' === $name) { $errors[] = sprintf('Pozycja %s: podaj nazwę części.', $number); continue; }
            $code = trim((string) ($item['productCode'] ?? ''));
            $product = '' === $code ? null : $this->productByCode($code);
            if ('' !== $code && null === $product) { $errors[] = sprintf('Pozycja %s: nie ma produktu o kodzie „%s”.', $number, $code); continue; }
            $valid[] = [$number, $name, $item, $product];
        }

        if ([] !== $errors) {
            return new JsonResponse(['error' => implode("\n", $errors)], Response::HTTP_UNPROCESSABLE_ENTITY);
        }

        foreach ($assembly->getPositions()->toArray() as $old) {
            $assembly->getPositions()->removeElement($old);
        }
        $this->entityManager->flush();

        foreach ($valid as [$number, $name, $item, $product]) {
            $position = new CatalogPosition($number, $this->percent($item['x'] ?? 50), $this->percent($item['y'] ?? 50), mb_substr($name, 0, 200));
            $position->setOemNumber($this->nullable(mb_substr((string) ($item['oem'] ?? ''), 0, 120)));
            $position->setAdditionalNumbers($this->nullable(mb_substr((string) ($item['additional'] ?? ''), 0, 255)));
            $position->setStandard($this->nullable(mb_substr((string) ($item['standard'] ?? ''), 0, 120)));
            $position->setExtraSpots($this->spots($item['extraSpots'] ?? []));
            $position->setQuantity(max(1, min(9999, (int) ($item['quantity'] ?? 1))));
            $position->setNote($this->nullable(mb_substr((string) ($item['note'] ?? ''), 0, 255)));
            $position->setProduct($product);
            $assembly->addPosition($position);
        }
        $this->entityManager->flush();

        return new JsonResponse(['saved' => count($valid)]);
    }

    #[Route('/zespol/{id}/usun', name: 'app_admin_catalog_assembly_delete', requirements: ['id' => '\d+'], methods: ['POST'])]
    public function assemblyDelete(Request $request, int $id): Response
    {
        $this->checkCsrf($request);
        $assembly = $this->assembly($id);
        $machineId = $assembly->getMachine()?->getId();
        $this->entityManager->remove($assembly);
        $this->entityManager->flush();
        $this->addFlash('success', 'Usunięto zespół.');

        return $this->redirectToRoute('app_admin_catalog_machine', ['id' => $machineId]);
    }

    /** Podpowiedzi produktow do powiazania pozycji (kod albo nazwa). */
    #[Route('/produkty', name: 'app_admin_catalog_products', methods: ['GET'])]
    public function products(Request $request): JsonResponse
    {
        $query = trim((string) $request->query->get('q'));
        if (mb_strlen($query) < 2) {
            return new JsonResponse([]);
        }

        $rows = $this->entityManager->createQueryBuilder()
            ->select('p.code', 't.name')
            ->from(Product::class, 'p')
            ->join('p.translations', 't')
            ->where('LOWER(p.code) LIKE :q OR LOWER(t.name) LIKE :q')
            ->setParameter('q', '%' . mb_strtolower($query) . '%')
            ->orderBy('t.name', 'ASC')
            ->setMaxResults(15)
            ->getQuery()
            ->getArrayResult();

        $unique = [];
        foreach ($rows as $row) { $unique[$row['code']] ??= $row; }

        return new JsonResponse(array_values($unique));
    }

    private function storeDiagram(UploadedFile $file): ?string
    {
        $extension = strtolower($file->getClientOriginalExtension());
        if (!isset(self::ALLOWED_TYPES[$extension]) || $file->getSize() > self::MAX_UPLOAD || !$file->isValid()) {
            $this->addFlash('error', 'Rysunek: dozwolone SVG, PNG, JPG lub WEBP do 10 MB.');

            return null;
        }

        if ('svg' === $extension) {
            $content = (string) file_get_contents($file->getPathname());
            // SVG moze zawierac skrypty - odrzucamy podejrzane pliki.
            if (1 === preg_match('/<script|\son\w+\s*=|javascript:|<foreignObject/i', $content)) {
                $this->addFlash('error', 'Plik SVG zawiera skrypty lub elementy interaktywne – zapisz go ponownie jako czysty rysunek albo wgraj PNG/JPG.');

                return null;
            }
        } elseif (false === @getimagesize($file->getPathname())) {
            $this->addFlash('error', 'Plik nie wygląda na obraz.');

            return null;
        }

        $name = bin2hex(random_bytes(8)) . '.' . ('jpeg' === $extension ? 'jpg' : $extension);
        $file->move($this->publicDir . '/' . self::UPLOAD_DIR, $name);

        return self::UPLOAD_DIR . '/' . $name;
    }

    private function uniqueAssemblySlug(?CatalogMachine $machine, string $slug, ?CatalogAssembly $self = null): string
    {
        $candidate = $slug;
        $suffix = 2;
        while (null !== $machine && $machine->getAssemblies()->exists(static fn ($k, CatalogAssembly $a): bool => $a !== $self && $a->getSlug() === $candidate)) {
            $candidate = $slug . '-' . $suffix++;
        }

        return $candidate;
    }

    private function machine(int $id): CatalogMachine
    {
        return $this->entityManager->find(CatalogMachine::class, $id) ?? throw new NotFoundHttpException();
    }

    private function assembly(int $id): CatalogAssembly
    {
        return $this->entityManager->find(CatalogAssembly::class, $id) ?? throw new NotFoundHttpException();
    }

    private function productByCode(string $code): ?Product
    {
        $code = trim($code);

        return '' === $code ? null : $this->entityManager->getRepository(Product::class)->findOneBy(['code' => $code]);
    }

    private function checkCsrf(Request $request): void
    {
        if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
            throw $this->createAccessDeniedException('Nieprawidłowy token CSRF.');
        }
    }

    private function slug(string $text): string
    {
        return mb_substr((new AsciiSlugger('pl'))->slug(mb_strtolower(trim($text)))->toString(), 0, 120) ?: 'katalog';
    }

    private function nullable(mixed $value): ?string
    {
        $value = trim((string) $value);

        return '' === $value ? null : $value;
    }

    /** @return list<array{0: float, 1: float}> */
    private function spots(mixed $value): array
    {
        $spots = array_filter(is_array($value) ? $value : [], static fn ($s): bool => is_array($s) && isset($s[0], $s[1]) && is_numeric($s[0]) && is_numeric($s[1]));

        return array_map(fn (array $s): array => [$this->percent($s[0]), $this->percent($s[1])], array_slice(array_values($spots), 0, 20));
    }

    private function percent(mixed $value): float
    {
        return max(0.0, min(100.0, round((float) $value, 2)));
    }
}
