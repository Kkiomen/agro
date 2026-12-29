<?php

declare(strict_types=1);

namespace App\Controller\Shop;

use App\Entity\Product\Product;
use Doctrine\ORM\EntityManagerInterface;
use Sylius\Component\Channel\Context\ChannelContextInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

/** Wyszukiwanie lozysk, simmeringow, oringow, pasow i wezy po wymiarach zmierzonych suwmiarka. */
final class DimensionSearchController extends AbstractController
{
    /** Rodzaj czesci => [etykieta, slowa w nazwie, wymiary pokazywane w formularzu]. */
    public const TYPES = [
        'lozysko' => ['Łożysko', ['łożysko'], ['d', 'D', 'B']],
        'simmering' => ['Simmering / uszczelniacz', ['simmering', 'uszczelniacz', 'pierścień uszczelniający'], ['d', 'D', 'B']],
        'oring' => ['Oring', ['oring', 'o-ring'], ['d', 'B']],
        'pasek' => ['Pasek klinowy', ['pasek', 'pas klinowy'], ['B', 'L']],
        'waz' => ['Wąż hydrauliczny', ['wąż'], ['d', 'L']],
        '' => ['Dowolna część', [], ['d', 'D', 'B', 'L']],
    ];

    private const FIELDS = ['d' => 'dimInner', 'D' => 'dimOuter', 'B' => 'dimWidth', 'L' => 'dimLength'];

    public function __construct(private readonly EntityManagerInterface $entityManager, private readonly ChannelContextInterface $channelContext)
    {
    }

    #[Route('/{_locale}/szukaj-po-wymiarach', name: 'app_shop_dimension_search', requirements: ['_locale' => '^[A-Za-z]{2,4}(_([A-Za-z]{4}|[0-9]{3}))?(_([A-Za-z]{2}|[0-9]{3}))?$'], methods: ['GET'])]
    public function __invoke(Request $request): Response
    {
        $type = (string) $request->query->get('typ', 'lozysko');
        $type = isset(self::TYPES[$type]) ? $type : '';
        $tolerance = min(5.0, max(0.0, (float) str_replace(',', '.', (string) $request->query->get('tol', '0.5'))));

        $values = [];
        foreach (array_keys(self::FIELDS) as $key) {
            $raw = str_replace(',', '.', trim((string) $request->query->get('w' . $key, '')));
            $values[$key] = is_numeric($raw) && (float) $raw > 0 ? (float) $raw : null;
        }
        $searched = [] !== array_filter($values);

        $results = [];
        if ($searched) {
            $qb = $this->entityManager->createQueryBuilder()
                ->select('p', 't')->from(Product::class, 'p')
                ->join('p.translations', 't', 'WITH', 't.locale = :locale')
                ->where('p.enabled = true')->andWhere(':channel MEMBER OF p.channels')
                ->setParameter('locale', $request->getLocale())
                ->setParameter('channel', $this->channelContext->getChannel())
                ->orderBy('t.name', 'ASC')
                ->setMaxResults(96);
            foreach ($values as $key => $value) {
                if (null !== $value) {
                    $field = self::FIELDS[$key];
                    $qb->andWhere(sprintf('p.%1$s BETWEEN :%1$sMin AND :%1$sMax', $field))
                        ->setParameter($field . 'Min', $value - $tolerance - 0.001)
                        ->setParameter($field . 'Max', $value + $tolerance + 0.001);
                }
            }
            $words = self::TYPES[$type][1];
            if ([] !== $words) {
                $or = $qb->expr()->orX();
                foreach ($words as $i => $word) {
                    $or->add('LOWER(t.name) LIKE :w' . $i);
                    $qb->setParameter('w' . $i, '%' . $word . '%');
                }
                $qb->andWhere($or);
            }
            $results = $qb->getQuery()->getResult();
        }

        return $this->render('shop/dimensions/index.html.twig', [
            'types' => self::TYPES,
            'type' => $type,
            'values' => $values,
            'tolerance' => $tolerance,
            'searched' => $searched,
            'results' => $results,
        ]);
    }
}
