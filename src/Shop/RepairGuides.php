<?php

declare(strict_types=1);

namespace App\Shop;

/**
 * Nietypowe naprawy opisane przez uzytkownikow forow. Tresc wlasnymi slowami w templates/shop/guides/articles/*,
 * tu dane na liste, link do zapytania o czesc i zrodla.
 */
final class RepairGuides
{
    private const ELEKTRODA = 'https://www.elektroda.pl/rtvforum/topic';
    private const TBN = 'https://www.tractorbynet.com/forums/threads/';

    public const GUIDES = [
        'ladowanie-dopiero-na-wysokich-obrotach' => [
            'title' => 'Alternator ładuje dopiero na wysokich obrotach', 'lead' => 'Regulator nowy, diody dobre, a prądu nie ma. Naprawa kosztowała tyle, co jedna żaróweczka.',
            'icon' => 'tabler:bolt', 'minutes' => 3, 'topic' => 'Elektryka', 'part' => 'żarówka kontrolki ładowania 12 V 4 W albo regulator napięcia alternatora',
            'sources' => [['Elektroda: C-360, alternator nie ładuje mimo nowego regulatora', self::ELEKTRODA . '3585960.html', 'pl']],
        ],
        'rozrusznik-milczy-klema-i-akumulator' => [
            'title' => 'Kontrolki świecą, a rozrusznik milczy', 'lead' => 'Rozrusznik dwa razy przeszedł próbę na stole. Winna była nowa klema, której nikt nie podejrzewał.',
            'icon' => 'tabler:battery', 'minutes' => 4, 'topic' => 'Elektryka', 'part' => 'klemy, przewód masowy albo akumulator',
            'sources' => [['TractorByNet: Ground Issues?', self::TBN . 'ground-issues.447551/', 'en'], ['Elektroda: C-328 z silnikiem C-330, problem z rozruchem', self::ELEKTRODA . '4108371.html', 'pl']],
        ],
        'ciagnik-gasnie-jakby-brakowalo-paliwa' => [
            'title' => 'Ciągnik gaśnie, jakby brakowało paliwa', 'lead' => 'Zbiornik pełny, filtry nowe, a silnik staje pod obciążeniem. Trzy przypadki, w których winny był drobiazg w drodze paliwa.',
            'icon' => 'tabler:gas-station', 'minutes' => 4, 'topic' => 'Silnik i paliwo', 'part' => 'kranik paliwa, przewód paliwowy lub filtr paliwa',
            'sources' => [['Elektroda: C-360 gaśnie przy głębokim talerzowaniu', self::ELEKTRODA . '3717643.html', 'pl'], ['TractorByNet: L3430 Blocked Fuel Pick Up Causing Stalling', self::TBN . 'l3430-blocked-fuel-pick-up-causing-stalling.228095/', 'en']],
        ],
        'c-330m-gasnie-po-puszczeniu-sprzegla' => [
            'title' => 'C-330M gaśnie na luzie po puszczeniu sprzęgła', 'lead' => 'Wygląda na sprzęgło, a to nakrętka w skrzyni biegów. Jak odróżnić jedno od drugiego.',
            'icon' => 'tabler:manual-gearbox', 'minutes' => 4, 'topic' => 'Napęd', 'part' => 'nakrętka i podkładka zabezpieczająca wałka skrzyni biegów C-330M',
            'sources' => [['Elektroda: Ursus C-330, skrzynia albo sprzęgło', self::ELEKTRODA . '2658095.html', 'pl']],
        ],
        'nowe-sprzeglo-a-ciagnik-dalej-jedzie' => [
            'title' => 'Nowe sprzęgło, a ciągnik dalej jedzie', 'lead' => 'Ciągnik rozpołowiony, tarcza wymieniona i nic. Zanim zrobisz to samo, sprawdź jeden wałek.',
            'icon' => 'tabler:settings', 'minutes' => 3, 'topic' => 'Napęd', 'part' => 'wałek i widełki sprzęgła T-25',
            'sources' => [['Elektroda: Władimirec T-25 nie reaguje na pedał sprzęgła', self::ELEKTRODA . '3467945.html', 'pl']],
        ],
        'zapieczony-wal-wom' => [
            'title' => 'Zapieczony wał WOM nie chce się rozsunąć', 'lead' => 'Co działa, czego nie robić ciągnikiem i jak przechować wał przez zimę.',
            'icon' => 'tabler:arrows-horizontal', 'minutes' => 4, 'topic' => 'Napęd', 'part' => 'wał przegubowo-teleskopowy, krzyżak lub osłona wału',
            'sources' => [['TractorByNet: Stuck PTO shaft saga', self::TBN . 'stuck-pto-shaft-saga.236908/', 'en'], ['TractorByNet: Stuck PTO shaft', self::TBN . 'stuck-pto-shaft.438303/', 'en']],
        ],
        'olej-hydrauliczny-sie-pieni' => [
            'title' => 'Hydraulika szarpie, a olej się pieni', 'lead' => 'Nowy olej i filtry nie pomogły. Wystarczyły dwa oringi w miejscu, z którego nic nie ciekło.',
            'icon' => 'tabler:droplet', 'minutes' => 3, 'topic' => 'Hydraulika', 'part' => 'oringi lub filtr hydrauliki',
            'sources' => [['TractorByNet: dk-65 hydraulics real jerky', self::TBN . 'dk-65-hydraulics-real-jerky.299612/', 'en']],
        ],
        'prasa-pika-a-elektronika-jest-dobra' => [
            'title' => 'Prasa zgłasza błąd, a elektronika jest dobra', 'lead' => 'Alarm wracał po każdym skasowaniu. Komputer miał rację – chodziło o sprężynę.',
            'icon' => 'tabler:bell-ringing', 'minutes' => 3, 'topic' => 'Maszyny', 'part' => 'sprężyna lub wyłącznik krańcowy obwiązywacza prasy',
            'sources' => [['Elektroda: sterownik prasy New Holland 658, pikanie przy obwiązywaczu', self::ELEKTRODA . '2359367.html', 'pl']],
        ],
        'zapieczone-lozysko-w-gniezdzie' => [
            'title' => 'Pierścień łożyska został w gnieździe', 'lead' => 'Nie ma go za co złapać. Sztuczka ze spawem, która wykorzystuje kurczenie się metalu.',
            'icon' => 'tabler:circle-dot', 'minutes' => 4, 'topic' => 'Maszyny', 'part' => 'łożysko i uszczelniacz',
            'sources' => [['TractorByNet: Welding a bearing out', self::TBN . 'welding-a-bearing-out.143522/', 'en']],
        ],
    ];
}
