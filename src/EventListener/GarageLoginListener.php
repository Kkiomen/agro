<?php

declare(strict_types=1);

namespace App\EventListener;

use App\Entity\Customer\Customer;
use App\Shop\Garage;
use Sylius\Component\Core\Model\ShopUserInterface;
use Symfony\Component\EventDispatcher\Attribute\AsEventListener;
use Symfony\Component\Security\Http\Event\LoginSuccessEvent;

/** Po zalogowaniu w sklepie maszyny zapisane jako gosc trafiaja na konto. */
#[AsEventListener]
final class GarageLoginListener
{
    public function __construct(private readonly Garage $garage)
    {
    }

    public function __invoke(LoginSuccessEvent $event): void
    {
        $user = $event->getUser();
        if ($user instanceof ShopUserInterface && $user->getCustomer() instanceof Customer) {
            $this->garage->mergeGuestMachinesInto($user->getCustomer());
        }
    }
}
