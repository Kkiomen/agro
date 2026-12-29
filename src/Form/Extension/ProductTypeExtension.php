<?php

declare(strict_types=1);

namespace App\Form\Extension;

use App\Entity\Product\Product;
use Sylius\Bundle\ProductBundle\Form\Type\ProductType;
use Symfony\Component\Form\AbstractTypeExtension;
use Symfony\Component\Form\Extension\Core\Type\ChoiceType;
use Symfony\Component\Form\Extension\Core\Type\MoneyType;
use Symfony\Component\Form\Extension\Core\Type\NumberType;
use Symfony\Component\Form\Extension\Core\Type\TextareaType;
use Symfony\Component\Form\Extension\Core\Type\TextType;
use Symfony\Component\Form\FormBuilderInterface;
use Symfony\Component\Validator\Constraints as Assert;

/** Pola AgroSello w formularzu produktu: jakosc, zamiennosc, numery, kaucja, wymiary. */
final class ProductTypeExtension extends AbstractTypeExtension
{
    public static function getExtendedTypes(): iterable
    {
        return [ProductType::class];
    }

    public function buildForm(FormBuilderInterface $builder, array $options): void
    {
        $dimension = static fn (string $label): array => [
            'label' => $label,
            'required' => false,
            'scale' => 2,
            'html5' => true,
            'attr' => ['step' => '0.01', 'min' => 0],
            'constraints' => [new Assert\PositiveOrZero()],
        ];

        $builder
            ->add('partQuality', ChoiceType::class, [
                'label' => 'Jakość części',
                'required' => false,
                'placeholder' => '— nie określono —',
                'choices' => array_flip(Product::QUALITIES),
            ])
            ->add('interchangeGroup', TextType::class, [
                'label' => 'Grupa zamienności',
                'required' => false,
                'help' => 'Produkty z tą samą grupą pokazują się jako wzajemne zamienniki (np. „pompa-wody-mtz”).',
                'constraints' => [new Assert\Length(max: 64)],
            ])
            ->add('partNumbersText', TextareaType::class, [
                'label' => 'Numery części (OEM, zamienników, stare)',
                'required' => false,
                'help' => 'Jeden numer na linię: „numer | typ | marka”. Typ: oem, zamiennik, stary, producent. Np. „240-1307010-A | oem | MTZ”. Klient znajdzie produkt po każdym z tych numerów, także wpisanym bez kresek i spacji.',
                'attr' => ['rows' => 5, 'placeholder' => "240-1307010-A | oem | MTZ\n50-1307010 | stary\nWP-240 | producent | Bepco"],
            ])
            ->add('coreDeposit', MoneyType::class, [
                'label' => 'Kaucja za zużytą część (zwrotna)',
                'required' => false,
                'currency' => 'PLN',
                'divisor' => 100,
                'help' => 'Dla części regenerowanych: doliczana do zamówienia i zwracana po odesłaniu starej sztuki.',
            ])
            ->add('dimInner', NumberType::class, $dimension('Średnica wewnętrzna d [mm]'))
            ->add('dimOuter', NumberType::class, $dimension('Średnica zewnętrzna D [mm]'))
            ->add('dimWidth', NumberType::class, $dimension('Szerokość / wysokość B [mm]'))
            ->add('dimLength', NumberType::class, $dimension('Długość L [mm] (pasy, węże)'))
        ;
    }
}
