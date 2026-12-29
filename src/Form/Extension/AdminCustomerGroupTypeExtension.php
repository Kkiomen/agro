<?php

declare(strict_types=1);

namespace App\Form\Extension;

use Sylius\Bundle\AdminBundle\Form\Type\CustomerGroupType;
use Symfony\Component\Form\AbstractTypeExtension;
use Symfony\Component\Form\Extension\Core\Type\CheckboxType;
use Symfony\Component\Form\Extension\Core\Type\NumberType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\Validator\Constraints as Assert;

final class AdminCustomerGroupTypeExtension extends AbstractTypeExtension
{
    public static function getExtendedTypes(): iterable
    {
        return [CustomerGroupType::class];
    }

    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('discountPercent', NumberType::class, [
                'label' => 'Rabat grupy [%]',
                'required' => false,
                'scale' => 2,
                'help' => 'Obniża ceny wszystkich produktów dla klientów z tej grupy (np. warsztaty 8%, sklepy 15%). Promocje liczą się od ceny po rabacie.',
                'constraints' => [new Assert\Range(min: 0, max: 90)],
            ])
            ->add('showNetPrices', CheckboxType::class, ['label' => 'Pokazuj klientom ceny netto jako główne', 'required' => false])
        ;
    }
}
