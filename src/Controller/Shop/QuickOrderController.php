<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Shop\CartFiller;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\File\UploadedFile;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/**
 * Szybkie zamowienie: lista "numer ilosc" wklejona z Excela/maila albo plik CSV.
 * Rozpoznaje kody sklepu, numery OEM, zamiennikow i katalogowe.
 */
final class QuickOrderController extends AbstractController
{
    private const CSRF = 'agrosello_quick_order';
    private const MAX_FILE = 2 * 1024 * 1024;

    public function __construct(private readonly CartFiller $cartFiller)
    {
    }

    #[Route('/{_locale}/szybkie-zamowienie', name: 'app_shop_quick_order', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'], methods: ['GET', 'POST'])]
    public function __invoke(Request $request): Response
    {
        $text = '';
        $rows = [];
        $errors = [];

        if ($request->isMethod('POST')) {
            if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
                $errors[] = 'Sesja wygasła – wyślij ponownie.';
            } else {
                $text = (string) $request->request->get('lines', '');
                $file = $request->files->get('file');
                if ($file instanceof UploadedFile) {
                    if (!$file->isValid() || $file->getSize() > self::MAX_FILE || !in_array(strtolower($file->getClientOriginalExtension()), ['csv', 'txt'], true)) {
                        $errors[] = 'Plik: dozwolony CSV lub TXT do 2 MB (z Excela: Plik → Zapisz jako → CSV).';
                    } else {
                        $content = (string) file_get_contents($file->getPathname());
                        if (!mb_check_encoding($content, 'UTF-8')) {
                            $content = (string) mb_convert_encoding($content, 'UTF-8', 'Windows-1250');
                        }
                        $text = trim($text . "\n" . preg_replace('/^\xEF\xBB\xBF/', '', $content));
                    }
                }

                $rows = $this->parse($text);
                if ([] === $rows && [] === $errors) {
                    $errors[] = 'Nie znaleźliśmy żadnej pozycji. Wpisz po jednej w linii: numer i ilość.';
                }

                if ($request->request->has('add') && [] === $errors) {
                    $lines = [];
                    foreach ($rows as $row) {
                        if (null !== $row['variant']) {
                            $lines[] = ['variant' => $row['variant'], 'quantity' => $row['quantity']];
                        }
                    }
                    $result = $this->cartFiller->addMany($lines);
                    if ([] !== $result['added']) {
                        $this->addFlash('success', sprintf('Dodano do koszyka %d %s.', count($result['added']), $this->plural(count($result['added']))));
                    }
                    foreach ($result['problems'] as $problem) {
                        $this->addFlash('error', $problem);
                    }
                    if ([] === $result['problems']) {
                        return $this->redirectToRoute('sylius_shop_cart_summary');
                    }
                }
            }
        }

        return $this->render('shop/quick_order/index.html.twig', [
            'text' => $text,
            'rows' => $rows,
            'errors' => $errors,
            'csrf_id' => self::CSRF,
            'found' => count(array_filter($rows, static fn (array $r): bool => null !== $r['variant'])),
        ]);
    }

    /**
     * Linie w formatach: "numer ilosc", "numer;ilosc", "numer,ilosc", "numer<TAB>ilosc", "ilosc x numer", sam numer (=1 szt.).
     *
     * @return list<array{line: int, number: string, quantity: int, variant: mixed, matches: int}>
     */
    private function parse(string $text): array
    {
        $rows = [];
        $merged = [];
        foreach (preg_split('/\R/', $text) ?: [] as $index => $line) {
            $line = trim($line);
            if ('' === $line || str_starts_with($line, '#')) {
                continue;
            }
            if (count($rows) >= CartFiller::MAX_LINES) {
                break;
            }

            $quantity = 1;
            if (1 === preg_match('/^(\d{1,4})\s*(?:x|szt\.?|×)\s+(.+)$/iu', $line, $m)) {
                [$quantity, $number] = [(int) $m[1], $m[2]];
            } elseif (1 === preg_match('/^(.+?)[\s;,\t]+(\d{1,4})(?:\s*(?:szt\.?|pcs|x))?$/iu', $line, $m)) {
                [$number, $quantity] = [$m[1], (int) $m[2]];
            } else {
                $number = $line;
            }
            $number = trim($number, " \t;,\"'");
            // naglowek z pliku CSV
            if ($index === 0 && 1 === preg_match('/^(kod|numer|nr|indeks|symbol)/iu', $number) && 1 === $quantity && !preg_match('/\d/', $number)) {
                continue;
            }

            [$variant, $matches] = $this->cartFiller->resolve($number);
            $key = null !== $variant ? $variant->getCode() : 'x' . mb_strtolower($number);
            if (isset($merged[$key])) {
                $rows[$merged[$key]]['quantity'] += max(1, $quantity);
                continue;
            }
            $merged[$key] = count($rows);
            $rows[] = ['line' => $index + 1, 'number' => mb_substr($number, 0, 80), 'quantity' => max(1, min(9999, $quantity)), 'variant' => $variant, 'matches' => $matches];
        }

        return $rows;
    }

    private function plural(int $n): string
    {
        return 1 === $n ? 'pozycję' : ($n % 10 >= 2 && $n % 10 <= 4 && ($n % 100 < 10 || $n % 100 >= 20) ? 'pozycje' : 'pozycji');
    }
}
