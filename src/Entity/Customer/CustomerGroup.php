<?php

declare(strict_types=1);

namespace App\Entity\Customer;

use Doctrine\ORM\Mapping as ORM;
use Sylius\Component\Customer\Model\CustomerGroup as BaseCustomerGroup;

#[ORM\Entity]
#[ORM\Table(name: 'sylius_customer_group')]
class CustomerGroup extends BaseCustomerGroup
{
    /** Rabat od cen katalogowych dla calej grupy, w procentach (np. 8.5). */
    #[ORM\Column(name: 'discount_percent', type: 'decimal', precision: 5, scale: 2, nullable: true)]
    private ?string $discountPercent = null;

    /** Czy klienci grupy widza ceny netto jako glowne. */
    #[ORM\Column(name: 'show_net_prices', options: ['default' => false])]
    private bool $showNetPrices = false;

    public function getDiscountPercent(): float { return (float) ($this->discountPercent ?? 0); }
    public function setDiscountPercent(?float $percent): void
    {
        $this->discountPercent = null !== $percent && $percent > 0 ? (string) round(min(90.0, $percent), 2) : null;
    }
    public function isShowNetPrices(): bool { return $this->showNetPrices; }
    public function setShowNetPrices(bool $show): void { $this->showNetPrices = $show; }
}
