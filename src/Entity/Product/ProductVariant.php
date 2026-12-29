<?php

declare(strict_types=1);

namespace App\Entity\Product;

use Doctrine\ORM\Mapping as ORM;
use Sylius\AdyenPlugin\Entity\CommodityCodeAwareInterface;
use Sylius\AdyenPlugin\Entity\CommodityCodeAwareTrait;
use Sylius\Component\Core\Model\ProductVariant as BaseProductVariant;
use Sylius\Component\Product\Model\ProductVariantTranslationInterface;
use Sylius\MolliePlugin\Entity\ProductVariantInterface;
use Sylius\MolliePlugin\Entity\RecurringProductVariantTrait;

#[ORM\Entity]
#[ORM\Table(name: 'sylius_product_variant')]
class ProductVariant extends BaseProductVariant implements ProductVariantInterface, CommodityCodeAwareInterface
{
    use RecurringProductVariantTrait, CommodityCodeAwareTrait;

    /** Stan u dostawcy (hurtowni). Null = nie wiemy / brak w ofercie dostawcy. */
    #[ORM\Column(name: 'supplier_on_hand', nullable: true)]
    private ?int $supplierOnHand = null;

    /** Ile dni roboczych trwa sprowadzenie od dostawcy. */
    #[ORM\Column(name: 'supplier_lead_days', type: 'smallint', nullable: true)]
    private ?int $supplierLeadDays = null;

    #[ORM\Column(name: 'supplier_updated_at', type: 'datetime_immutable', nullable: true)]
    private ?\DateTimeImmutable $supplierUpdatedAt = null;

    protected function createTranslation(): ProductVariantTranslationInterface
    {
        return new ProductVariantTranslation();
    }

    public function getSupplierOnHand(): ?int { return $this->supplierOnHand; }
    public function setSupplierOnHand(?int $supplierOnHand): void { $this->supplierOnHand = null !== $supplierOnHand ? max(0, $supplierOnHand) : null; }
    public function getSupplierLeadDays(): ?int { return $this->supplierLeadDays; }
    public function setSupplierLeadDays(?int $days): void { $this->supplierLeadDays = null !== $days ? max(0, min(365, $days)) : null; }
    public function getSupplierUpdatedAt(): ?\DateTimeImmutable { return $this->supplierUpdatedAt; }
    public function setSupplierUpdatedAt(?\DateTimeImmutable $at): void { $this->supplierUpdatedAt = $at; }
}
