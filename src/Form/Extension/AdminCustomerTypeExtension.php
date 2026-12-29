<?php

declare(strict_types=1);

namespace App\Form\Extension;

use App\B2B\CompanyLookup;
use Sylius\Bundle\AdminBundle\Form\Type\CustomerType;
use Symfony\Component\Form\AbstractTypeExtension;
use Symfony\Component\Form\Extension\Core\Type\IntegerType;
use Symfony\Component\Form\Extension\Core\Type\MoneyType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\Validator\Constraints as Assert;

/** Dane firmy i warunki platnosci klienta - tylko w panelu admina (nie w profilu klienta w sklepie). */
final class AdminCustomerTypeExtension extends AbstractTypeExtension
{
    public static function getExtendedTypes(): iterable
    {
        return [CustomerType::class];
    }

    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $builder
            ->add('companyName', TextType::class, ['label' => 'Nazwa firmy', 'required' => false, 'constraints' => [new Assert\Length(max: 255)]])
            ->add('companyNip', TextType::class, [
                'label' => 'NIP',
                'required' => false,
                'constraints' => [new Assert\Callback(static function (?string $nip, $context): void {
                    if (null !== $nip && '' !== $nip && !CompanyLookup::isValidNip($nip)) {
                        $context->addViolation('Niepoprawny NIP (suma kontrolna się nie zgadza).');
                    }
                })],
            ])
            ->add('paymentTermDays', IntegerType::class, [
                'label' => 'Przelew z odroczonym terminem [dni]',
                'required' => false,
                'help' => 'Puste = brak. Klient zobaczy płatność „Przelew z terminem” przy zamówieniu.',
                'constraints' => [new Assert\Range(min: 1, max: 120)],
            ])
            ->add('creditLimit', MoneyType::class, ['label' => 'Limit kupiecki', 'required' => false, 'currency' => 'PLN', 'divisor' => 100])
        ;
    }
}
