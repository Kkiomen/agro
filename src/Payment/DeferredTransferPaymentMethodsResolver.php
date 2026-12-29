<?php

declare(strict_types=1);

namespace App\Payment;

use App\Entity\Customer\Customer;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Core\Model\OrderInterface;
use Sylius\Component\Core\Model\PaymentInterface as CorePaymentInterface;
use Sylius\Component\Payment\Model\PaymentInterface;
use Sylius\Component\Payment\Model\PaymentMethodInterface;
use Sylius\Component\Payment\Resolver\PaymentMethodsResolverInterface;
use Symfony\Component\DependencyInjection\Attribute\AsDecorator;
use Symfony\Component\DependencyInjection\Attribute\AutowireDecorated;

/**
 * Metoda "Przelew z odroczonym terminem" (kod deferred_transfer) tylko dla klientow z przyznanym terminem platnosci
 * i tylko w granicach limitu kupieckiego (limit minus nieoplacone zamowienia z odroczonym terminem).
 */
#[AsDecorator('sylius.resolver.payment_methods')]
final class DeferredTransferPaymentMethodsResolver implements PaymentMethodsResolverInterface
{
    public const METHOD_CODE = 'deferred_transfer';

    public function __construct(
        #[AutowireDecorated] private readonly PaymentMethodsResolverInterface $inner,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function getSupportedMethods(PaymentInterface $subject): array
    {
        $methods = $this->inner->getSupportedMethods($subject);
        if ($this->isAllowed($subject)) {
            return $methods;
        }

        return array_values(array_filter($methods, static fn (PaymentMethodInterface $m): bool => self::METHOD_CODE !== $m->getCode()));
    }

    public function supports(PaymentInterface $subject): bool
    {
        return $this->inner->supports($subject);
    }

    private function isAllowed(PaymentInterface $payment): bool
    {
        $order = $payment instanceof CorePaymentInterface ? $payment->getOrder() : null;
        $customer = $order instanceof OrderInterface ? $order->getCustomer() : null;
        if (!$customer instanceof Customer || null === $customer->getPaymentTermDays()) {
            return false;
        }
        if (null === $customer->getCreditLimit()) {
            return true;
        }

        $unpaid = (int) $this->entityManager->createQueryBuilder()
            ->select('COALESCE(SUM(p.amount), 0)')
            ->from(\App\Entity\Payment\Payment::class, 'p')
            ->join('p.order', 'o')
            ->join('p.method', 'm')
            ->where('o.customer = :customer')
            ->andWhere('m.code = :code')
            ->andWhere('p.state IN (:open)')
            ->andWhere('o.state = :new')
            ->andWhere('o != :current')
            ->setParameter('customer', $customer)
            ->setParameter('code', self::METHOD_CODE)
            ->setParameter('open', [PaymentInterface::STATE_NEW, PaymentInterface::STATE_PROCESSING, PaymentInterface::STATE_AUTHORIZED])
            ->setParameter('new', OrderInterface::STATE_NEW)
            ->setParameter('current', $order)
            ->getQuery()->getSingleScalarResult();

        return $unpaid + $order->getTotal() <= $customer->getCreditLimit();
    }
}
