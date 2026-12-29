<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\B2B\CompanyLookup;
use App\Entity\Customer\Customer;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Customer\Context\CustomerContextInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/** "Dla firm": korzysci, wniosek o konto firmowe (NIP -> dane z wykazu VAT) i status wniosku. */
#[Route('/{_locale}', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'])]
final class B2BController extends AbstractController
{
    private const CSRF = 'agrosello_b2b';

    public function __construct(
        private readonly CompanyLookup $companyLookup,
        private readonly CustomerContextInterface $customerContext,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    #[Route('/dla-firm', name: 'app_shop_b2b', methods: ['GET', 'POST'])]
    public function index(Request $request): Response
    {
        $customer = $this->customerContext->getCustomer();
        $customer = $customer instanceof Customer && null !== $customer->getUser() ? $customer : null;
        $errors = [];
        $form = ['nip' => $customer?->getCompanyNip() ?? '', 'company' => $customer?->getCompanyName() ?? '', 'phone' => $customer?->getPhoneNumber() ?? ''];

        if ($request->isMethod('POST') && null !== $customer) {
            foreach (array_keys($form) as $field) {
                $form[$field] = trim((string) $request->request->get($field, ''));
            }
            if (!$this->isCsrfTokenValid(self::CSRF, (string) $request->request->get('_token'))) { $errors[] = 'Sesja wygasła – wyślij ponownie.'; }
            if (!CompanyLookup::isValidNip($form['nip'])) { $errors[] = 'NIP jest niepoprawny – sprawdź cyfry.'; }
            if (mb_strlen($form['company']) < 2) { $errors[] = 'Podaj nazwę firmy.'; }
            if (1 !== preg_match('/^[+\d][\d\s\-]{7,18}$/', $form['phone'])) { $errors[] = 'Podaj telefon do kontaktu.'; }

            if ([] === $errors) {
                $customer->setCompanyNip($form['nip']);
                $customer->setCompanyName(mb_substr($form['company'], 0, 255));
                $customer->setPhoneNumber(mb_substr($form['phone'], 0, 30));
                $customer->setB2bRequestedAt(new \DateTimeImmutable());
                $this->entityManager->flush();
                $this->addFlash('success', 'Wniosek przyjęty. Zweryfikujemy firmę i odezwiemy się w ciągu 1 dnia roboczego.');

                return $this->redirectToRoute('app_shop_b2b');
            }
        }

        return $this->render('shop/b2b/index.html.twig', [
            'customer' => $customer,
            'form' => $form,
            'errors' => $errors,
            'csrf_id' => self::CSRF,
        ]);
    }

    #[Route('/dla-firm/nip/{nip}', name: 'app_shop_b2b_nip', requirements: ['nip' => '[0-9\- ]{10,13}'], methods: ['GET'])]
    public function nip(Request $request, string $nip): JsonResponse
    {
        // prosty limit: najwyzej 20 sprawdzen NIP na sesje (wykaz MF ma limity zapytan)
        $session = $request->getSession();
        $count = (int) $session->get('agrosello_nip_lookups', 0);
        $session->set('agrosello_nip_lookups', $count + 1);
        if ($count >= 20) {
            return new JsonResponse(['error' => 'Za dużo zapytań – wpisz dane ręcznie.'], Response::HTTP_TOO_MANY_REQUESTS);
        }
        if (!CompanyLookup::isValidNip($nip)) {
            return new JsonResponse(['error' => 'Niepoprawny NIP.'], Response::HTTP_UNPROCESSABLE_ENTITY);
        }
        $company = $this->companyLookup->find($nip);

        return null !== $company
            ? new JsonResponse($company)
            : new JsonResponse(['error' => 'Nie znaleźliśmy firmy w wykazie VAT – wpisz nazwę ręcznie.'], Response::HTTP_NOT_FOUND);
    }
}
