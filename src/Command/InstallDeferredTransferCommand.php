<?php

declare(strict_types=1);

namespace App\Command;

use App\Payment\DeferredTransferPaymentMethodsResolver;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Channel\Repository\ChannelRepositoryInterface;
use Sylius\Component\Core\Factory\PaymentMethodFactoryInterface;
use Sylius\Component\Core\Model\ChannelInterface;
use Sylius\Component\Core\Model\PaymentMethodInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;
use Symfony\Component\DependencyInjection\Attribute\Autowire;

/** Tworzy metode platnosci "Przelew z odroczonym terminem" (widoczna tylko dla klientow z przyznanym terminem). */
#[AsCommand(name: 'app:b2b:install-deferred-transfer', description: 'Tworzy metodę płatności „Przelew z odroczonym terminem” dla klientów firmowych.')]
final class InstallDeferredTransferCommand extends Command
{
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        #[Autowire(service: 'sylius.factory.payment_method')]
        private readonly PaymentMethodFactoryInterface $paymentMethodFactory,
        #[Autowire(service: 'sylius.repository.channel')]
        private readonly ChannelRepositoryInterface $channelRepository,
    ) {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $io = new SymfonyStyle($input, $output);
        $repository = $this->entityManager->getRepository(\App\Entity\Payment\PaymentMethod::class);
        if (null !== $repository->findOneBy(['code' => DeferredTransferPaymentMethodsResolver::METHOD_CODE])) {
            $io->note('Metoda już istnieje.');

            return Command::SUCCESS;
        }

        /** @var PaymentMethodInterface $method */
        $method = $this->paymentMethodFactory->createWithGateway('offline');
        $method->setCode(DeferredTransferPaymentMethodsResolver::METHOD_CODE);
        $method->getGatewayConfig()?->setGatewayName('Offline');
        $method->setCurrentLocale('pl_PL');
        $method->setFallbackLocale('pl_PL');
        $method->setName('Przelew z odroczonym terminem (konto firmowe)');
        $method->setDescription('Zapłacisz przelewem w terminie przyznanym Twojej firmie – numer konta i termin znajdziesz na fakturze.');
        $method->setInstructions('Termin płatności liczymy od daty wystawienia faktury.');
        $method->setPosition(5);
        $method->setEnabled(true);
        foreach ($this->channelRepository->findAll() as $channel) {
            if ($channel instanceof ChannelInterface) {
                $method->addChannel($channel);
            }
        }
        $this->entityManager->persist($method);
        $this->entityManager->flush();
        $io->success('Dodano metodę „Przelew z odroczonym terminem”.');

        return Command::SUCCESS;
    }
}
