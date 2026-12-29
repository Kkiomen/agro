<?php

declare(strict_types=1);

namespace App\Command;

use App\Entity\Shop\StockAlert;
use App\Shop\Availability;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Channel\Repository\ChannelRepositoryInterface;
use Sylius\Component\Core\Model\ProductVariantInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;
use Symfony\Component\Mailer\MailerInterface;
use Symfony\Component\Mime\Email;
use Symfony\Component\Routing\Generator\UrlGeneratorInterface;
use Symfony\Component\Routing\RouterInterface;

/** Wysyla powiadomienia "czesc znow dostepna". Uruchamiaj z crona, np. co 30 minut. */
#[AsCommand(name: 'app:stock-alerts:send', description: 'Wysyła e-maile „część znów dostępna” do zapisanych klientów.')]
final class SendStockAlertsCommand extends Command
{
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly Availability $availability,
        private readonly MailerInterface $mailer,
        private readonly RouterInterface $router,
        private readonly ChannelRepositoryInterface $channelRepository,
    ) {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $io = new SymfonyStyle($input, $output);
        $channel = $this->channelRepository->findOneBy(['enabled' => true]);
        $from = $channel?->getContactEmail();
        if (null !== $channel && null !== $channel->getHostname()) {
            $this->router->getContext()->setHost($channel->getHostname());
        }

        $sent = 0;
        /** @var list<StockAlert> $alerts */
        $alerts = $this->entityManager->getRepository(StockAlert::class)->findBy(['notifiedAt' => null], ['createdAt' => 'ASC'], 500);
        foreach ($alerts as $alert) {
            $product = $alert->getProduct();
            $variant = $product->getEnabledVariants()->first();
            if (!$product->isEnabled() || !$variant instanceof ProductVariantInterface || !$this->availability->of($variant)['orderable']) {
                continue;
            }

            $url = $this->router->generate('sylius_shop_product_show', ['_locale' => $alert->getLocaleCode(), 'slug' => $product->getTranslation($alert->getLocaleCode())->getSlug()], UrlGeneratorInterface::ABSOLUTE_URL);
            $email = (new Email())
                ->to($alert->getEmail())
                ->subject(sprintf('Już jest: %s', $product->getName()))
                ->text(sprintf("Dzień dobry,\n\nczęść, na którą czekasz, jest znów dostępna:\n%s\n\n%s\n\nZamów, zanim się skończy.\nZespół AgroSello\n\nTo jednorazowe powiadomienie – nie wyślemy kolejnych.", $product->getName(), $url));
            if (null !== $from) {
                $email->from($from);
            }

            try {
                $this->mailer->send($email);
                $alert->markNotified();
                ++$sent;
            } catch (\Throwable $e) {
                $io->warning(sprintf('Nie wysłano do %s: %s', $alert->getEmail(), $e->getMessage()));
            }
        }
        $this->entityManager->flush();
        $io->success(sprintf('Wysłano powiadomień: %d (oczekujących sprawdzono: %d).', $sent, count($alerts)));

        return Command::SUCCESS;
    }
}
