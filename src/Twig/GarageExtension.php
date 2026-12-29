<?php

declare(strict_types=1);

namespace App\Twig;

use App\Fitment\FitmentFinder;
use App\Shop\Garage;
use Twig\Extension\AbstractExtension;
use Twig\TwigFunction;

final class GarageExtension extends AbstractExtension
{
    public function __construct(
        private readonly Garage $garage,
        private readonly FitmentFinder $finder,
        private readonly \Doctrine\ORM\EntityManagerInterface $entityManager,
        private readonly \Sylius\Component\Customer\Context\CustomerContextInterface $customerContext,
    ) {
    }

    public function getFunctions(): array
    {
        return [
            new TwigFunction('agrosello_garage', $this->garage->machines(...)),
            new TwigFunction('agrosello_garage_active', $this->garage->active(...)),
            new TwigFunction('agrosello_customer_lists', fn (): array => null !== $this->customerContext->getCustomer() ? $this->entityManager->getRepository(\App\Entity\Shop\ShoppingList::class)->findBy(['customer' => $this->customerContext->getCustomer()], ['updatedAt' => 'DESC'], 200) : []),
            new TwigFunction('agrosello_garage_fit', $this->garage->fit(...)),
            new TwigFunction('agrosello_fitments', $this->finder->confirmedOf(...)),
            new TwigFunction('agrosello_fitting_machines', $this->finder->machinesFor(...)),
            new TwigFunction('agrosello_similar', $this->finder->similarTo(...)),
            new TwigFunction('agrosello_machine_tree', $this->finder->tree(...)),
        ];
    }
}
