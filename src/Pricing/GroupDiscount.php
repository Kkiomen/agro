<?php

declare(strict_types=1);

namespace App\Pricing;

use App\Entity\Customer\CustomerGroup;
use Sylius\Component\Core\Model\CustomerInterface;
use Sylius\Component\Customer\Context\CustomerContextInterface;

/** Rabat procentowy grupy klienta (z kontekstu wyliczenia albo z zalogowanego klienta). */
final class GroupDiscount
{
    public function __construct(private readonly CustomerContextInterface $customerContext)
    {
    }

    /** @param array<string, mixed> $context */
    public function apply(int $price, array $context): int
    {
        $percent = $this->percent($context);

        return $percent > 0 ? (int) round($price * (1 - $percent / 100)) : $price;
    }

    /** @param array<string, mixed> $context */
    public function percent(array $context = []): float
    {
        $customer = $context['customer'] ?? null;
        if (!$customer instanceof CustomerInterface) {
            try {
                $customer = $this->customerContext->getCustomer();
            } catch (\Throwable) {
                return 0.0;
            }
        }
        $group = $customer instanceof CustomerInterface ? $customer->getGroup() : null;

        return $group instanceof CustomerGroup ? $group->getDiscountPercent() : 0.0;
    }
}
