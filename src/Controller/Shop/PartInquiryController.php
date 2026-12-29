<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Customer\Customer;
use App\Entity\Shop\PartInquiry;
use App\Shop\Garage;
use Doctrine\ORM\EntityManagerInterface;
use Psr\Log\LoggerInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Sylius\Component\Customer\Context\CustomerContextInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\HttpFoundation\File\UploadedFile;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Mailer\MailerInterface;
use Symfony\Component\Mime\Email;
use Symfony\Component\Routing\Attribute\Route;

/** "Nie wiesz, co zamowic? Wyslij zdjecie" - zapytanie ze zdjeciem czesci lub tabliczki znamionowej. */
final class PartInquiryController extends AbstractController
{
    private const CSRF = 'agrosello_part_inquiry';
    private const MAX_PHOTOS = 4;
    private const MAX_SIZE = 8 * 1024 * 1024;
    private const TYPES = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp', 'image/heic' => 'heic', 'image/heif' => 'heic'];

    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly CustomerContextInterface $customerContext,
        private readonly ChannelContextInterface $channelContext,
        private readonly Garage $garage,
        private readonly MailerInterface $mailer,
        private readonly LoggerInterface $logger,
        #[Autowire('%kernel.project_dir%/var/inquiries')]
        private readonly string $storageDir,
    ) {
    }

    #[Route('/{_locale}/dobierz-czesc', name: 'app_shop_part_inquiry', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'], methods: ['GET', 'POST'])]
    public function __invoke(Request $request): Response
    {
        $customer = $this->customerContext->getCustomer();
        $active = $this->garage->active();
        $form = [
            'name' => $customer instanceof Customer ? trim($customer->getFullName()) : '',
            'phone' => $customer?->getPhoneNumber() ?? '',
            'email' => $customer?->getEmail() ?? '',
            'machine' => mb_substr((string) $request->query->get('maszyna', ''), 0, 160) ?: ($active['label'] ?? ''),
            'message' => (string) $request->query->get('czesc', ''),
        ];
        $errors = [];

        if ($request->isMethod('POST')) {
            if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) {
                $errors[] = 'Sesja wygasła – wyślij formularz ponownie.';
            }
            // pole-pulapka na boty: ludzie go nie widza
            if ('' !== (string) $request->request->get('website')) {
                return $this->redirectToRoute('app_shop_part_inquiry', ['wyslano' => 1]);
            }
            foreach (array_keys($form) as $field) {
                $form[$field] = trim((string) $request->request->get($field, ''));
            }
            if (mb_strlen($form['name']) < 2) { $errors[] = 'Podaj imię lub nazwę firmy.'; }
            if (1 !== preg_match('/^[+\d][\d\s\-]{7,18}$/', $form['phone'])) { $errors[] = 'Podaj numer telefonu, np. 600 100 200.'; }
            if ('' !== $form['email'] && false === filter_var($form['email'], FILTER_VALIDATE_EMAIL)) { $errors[] = 'Adres e-mail wygląda na niepoprawny.'; }
            if (mb_strlen($form['machine']) < 2) { $errors[] = 'Napisz, do jakiej maszyny szukasz części.'; }

            /** @var list<UploadedFile> $files */
            $files = array_values(array_filter((array) $request->files->get('photos', []), static fn ($f): bool => $f instanceof UploadedFile));
            if ('' === $form['message'] && [] === $files) { $errors[] = 'Dodaj zdjęcie albo opisz, czego szukasz.'; }
            if (count($files) > self::MAX_PHOTOS) { $errors[] = sprintf('Możesz dodać najwyżej %d zdjęcia.', self::MAX_PHOTOS); }
            foreach ($files as $file) {
                if (!$file->isValid() || $file->getSize() > self::MAX_SIZE || !isset(self::TYPES[(string) $file->getMimeType()])) {
                    $errors[] = sprintf('Plik „%s”: dozwolone zdjęcia JPG, PNG, WEBP lub HEIC do 8 MB.', $file->getClientOriginalName());
                }
            }

            if ([] === $errors) {
                $inquiry = new PartInquiry(mb_substr($form['name'], 0, 120), mb_substr($form['phone'], 0, 30), mb_substr($form['machine'], 0, 160), mb_substr($form['message'], 0, 4000));
                $inquiry->setEmail('' !== $form['email'] ? mb_substr($form['email'], 0, 180) : null);
                $inquiry->setCustomer($customer instanceof Customer ? $customer : null);
                $photos = [];
                foreach ($files as $file) {
                    $name = date('Y/m/') . bin2hex(random_bytes(10)) . '.' . self::TYPES[(string) $file->getMimeType()];
                    $file->move($this->storageDir . '/' . dirname($name), basename($name));
                    $photos[] = $name;
                }
                $inquiry->setPhotos($photos);
                $this->entityManager->persist($inquiry);
                $this->entityManager->flush();
                $this->notifyShop($inquiry);

                return $this->redirectToRoute('app_shop_part_inquiry', ['wyslano' => $inquiry->getId()]);
            }
        }

        return $this->render('shop/inquiry/index.html.twig', [
            'form' => $form,
            'errors' => $errors,
            'sent' => $request->query->getInt('wyslano') > 0,
            'csrf_id' => self::CSRF,
        ]);
    }

    private function notifyShop(PartInquiry $inquiry): void
    {
        $shopEmail = $this->channelContext->getChannel()->getContactEmail();
        if (null === $shopEmail) {
            return;
        }
        try {
            $this->mailer->send((new Email())
                ->to($shopEmail)
                ->subject(sprintf('Nowe zapytanie o część #%d – %s', $inquiry->getId(), $inquiry->getMachine()))
                ->text(sprintf("Klient: %s\nTelefon: %s\nE-mail: %s\nMaszyna: %s\nZdjęcia: %d\n\n%s\n\nSzczegóły w panelu: Klienci → Zapytania o części.", $inquiry->getName(), $inquiry->getPhone(), $inquiry->getEmail() ?? '-', $inquiry->getMachine(), count($inquiry->getPhotos()), $inquiry->getMessage())));
        } catch (\Throwable $e) {
            // brak skonfigurowanej poczty nie moze blokowac zapytania - jest zapisane w panelu
            $this->logger->warning('Nie wyslano powiadomienia o zapytaniu: ' . $e->getMessage());
        }
    }
}
