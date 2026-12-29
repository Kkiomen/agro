<?php

declare(strict_types=1);

namespace App\Form\Extension;

use Sylius\Bundle\ProductBundle\Form\Type\ProductVariantType;
use Symfony\Component\Form\AbstractTypeExtension;
use Symfony\Component\Form\Extension\Core\Type\IntegerType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\Form\FormEvent;
use Symfony\Component\Form\FormEvents;
use Symfony\Component\Validator\Constraints as Assert;

/** Stan i termin u dostawcy - zwykle uzupelniane automatycznie z pliku hurtowni, tu do recznej korekty. */
final class ProductVariantTypeExtension extends AbstractTypeExtension
{
    public static function getExtendedTypes(): iterable
    {
        return [ProductVariantType::class];
    }

    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('supplierOnHand', IntegerType::class, [
                'label' => 'Stan u dostawcy [szt.]',
                'required' => false,
                'help' => 'Puste = nie wiemy. Aktualizuje się samo przy imporcie pliku dostawcy.',
                'constraints' => [new Assert\PositiveOrZero()],
            ])
            ->add('supplierLeadDays', IntegerType::class, [
                'label' => 'Czas dostawy od dostawcy [dni robocze]',
                'required' => false,
                'constraints' => [new Assert\Range(min: 0, max: 365)],
            ])
            ->addEventListener(FormEvents::POST_SUBMIT, static function (FormEvent $event): void {
                $variant = $event->getData();
                if (is_object($variant) && method_exists($variant, 'setSupplierUpdatedAt') && $event->getForm()->get('supplierOnHand')->getData() !== null) {
                    $variant->setSupplierUpdatedAt(new \DateTimeImmutable());
                }
            })
        ;
    }
}
