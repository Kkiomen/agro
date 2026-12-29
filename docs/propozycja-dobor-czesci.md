# Dobór części do maszyny: propozycja

Stan na 29.12.2026. Poniżej jest analiza sprzed budowy; opis „co już mamy” dotyczy stanu sprzed niej.

## Stan po decyzji: proof of concept (tylko lokalnie)

Decyzje: dopasowania potwierdza nasz specjalista, on też wskazuje części podobne. Na razie powstaje wersja na prezentację.

| Co | Gdzie |
|---|---|
| Dobór marka, model, silnik, układ, część | `/pl_PL/dobierz`, `/pl_PL/czesci-do/{maszyna}/{układ}` |
| Wyszukiwarka rozumiejąca potoczne nazwy i model | `src/Shop/PartQuery.php` (słownik), `PartSearch.php` |
| „Pasuje / Nie pasuje / brak potwierdzenia”, części podobne | karta produktu, reguły w `src/Fitment/FitmentFinder.php` |
| Panel specjalisty | admin, Katalog, „Dopasowanie części” |
| Dane pokazowe | `bin/console app:demo:load-fitment` (zeruje dopasowania i części podobne, także wpisane ręcznie) |

**Dopasowania, ceny i część numerów są pokazowe.** Numery „AS-…” są nasze, wymyślone. Przed sprzedażą każde dopasowanie musi sprawdzić specjalista. Zdjęcia to ilustracje 3D (`etc/demo/parts`), nie fotografie towaru.

Po wczytaniu danych na nowym środowisku miniatury tworzą się przy pierwszym wejściu, więc przed pokazem warto raz przejść przez strony.

## Rekomendacja

Rozbudować istniejące „Moje maszyny” do pełnego doboru: **marka → model → silnik → układ → część**. O rok pytać tylko wtedy, gdy rozróżnia części. Powiązania części z maszynami trzymać we własnej bazie i zacząć od około 10 najpopularniejszych ciągników. TecDoc na razie nie kupować, tylko poprosić o próbkę i wycenę.

Sklep w repozytorium to AgroSello, czyli części do ciągników i maszyn rolniczych, nie do aut. To zmienia odpowiedź na pytanie „skąd wziąć dane”. Gdyby w ofercie miały być też auta osobowe, właściwym źródłem dla nich jest TecDoc.

## Co już mamy

| Element | Stan | Czego brakuje |
|---|---|---|
| „Moje maszyny” (gość i konto) | działa, zapisuje rok i nr seryjny | rok i nr seryjny nie wpływają na dobór; silnika nie ma wcale |
| Znacznik „Pasuje do Twojej maszyny” | działa na liście i karcie produktu | porównuje fragmenty tekstu, więc się myli (niżej) |
| Katalogi z rysunkami | działają | 48 z 54 pozycji bez produktu |
| Szukanie po wymiarach, zapytanie ze zdjęciem | jest w kodzie | nic pilnego |
| Numery OEM i zamienniki | jest w kodzie | nic pilnego |
| Dane | 24 produkty, wszystkie demo; 4 maszyny | prawdziwy asortyment i powiązania |

W Jirze i Fireflies nie znalazłem ustaleń na ten temat.

### Błędy do naprawy niezależnie od reszty

Dopasowanie sprawdzone na metodach `Garage::aliases()` i `normalize()` z odtworzonym warunkiem z `fit()`:

| Maszyna klienta | Część opisana jako | Sklep mówi | Powinno być |
|---|---|---|---|
| Ursus C-360-3P | Ursus C-360 | Pasuje | zależy od układu: to inny silnik |
| Ursus C-360 | Ursus C-360-3P | Pasuje | jw. |
| MTZ-80 | MTZ-800 | Pasuje | brak potwierdzenia |
| Zetor 7211 | Zetor 5211-7745 | Brak potwierdzenia | zakres modeli nie jest rozumiany |
| dowolna | Uniwersalny | Brak potwierdzenia (z odczytu kodu) | część uniwersalna |

C-360 ma czterocylindrowy silnik S-4003, a C-360-3P trzycylindrowego Perkinsa AD3.152. Pompa wody do C-360-3P / MF 255 ma numer 41312874 i jest sprzedawana osobno od pompy do C-360. Fałszywe „Pasuje” oznacza więc zwrot i przestój maszyny.

Wyszukiwarka szuka całej frazy naraz. Te same warunki uruchomione na lokalnej bazie:

| Zapytanie | Wyniki |
|---|---|
| filtr oleju C-360 (podpowiedź ze strony głównej) | 0, choć są 2 filtry |
| łożysko 6206 (podpowiedź ze strony głównej) | 0, choć są 2 łożyska |
| pompa wody MTZ | 0, bo w nazwie jest „wodna” |
| MTZ-80 | 0, a „MTZ 80” daje 5 |
| rurka od chłodzenia | 0; takiej części nie ma w demo, a synonimów nie ma wcale |

## Jak robią to inni

| Sklep | Rozwiązanie | Co bierzemy |
|---|---|---|
| Kramp | marka → model, na stronie 128 marek | dwa pola wystarczą na start |
| Granit | marka/model, według opisu ponad 40 000 modeli 345 producentów, „My vehicles” | zapisane maszyny |
| CentrumRolnictwa.pl | drzewo: Ursus C-360 → układ chłodzenia → lista | **układ jako krok** i osobne adresy stron pod Google |
| ModelMatch (Shopify, rolnictwo) | model, silnik, zakres lat i nr seryjny | taki sam układ danych |
| Algolia (opis wdrożenia) | jedno powiązanie = jeden wiersz; osobno „pasuje”, „uniwersalna”, „nie pasuje” | te same stany |

Gotowej wtyczki do Syliusa nie znalazłem. Większość potrzebnych elementów i tak już mamy.

## Jak to ma działać dla klienta

Przykład „rurka od chłodzenia”:

1. Klient wybiera **Ursus → C-360**.
2. Sklep pyta o silnik, bo są dwa: „4 cylindry (S-4003)” czy „3 cylindry, Perkins (C-360-3P)”. Przy modelu z jednym silnikiem tego pytania nie ma.
3. Klient wybiera **Układ chłodzenia** albo wpisuje „rurka od chłodzenia”. Słownik wie, że rurka = wąż = przewód.
4. Sklep dopytuje jak sprzedawca: **górny, dolny czy termostatu?**
5. Widać pasujące części, zamienniki i dostępność. Gdy nic nie ma: „Wyślij zdjęcie, dobierzemy”, z wpisaną już maszyną.

Przy każdej części jest jeden z czterech stanów: **Pasuje**, **Nie pasuje**, **Uniwersalna – sprawdź wymiary**, **Niepotwierdzone – zapytaj**. „Pasuje” pojawia się tylko przy potwierdzonym powiązaniu, nigdy na podstawie podobnej nazwy.

## Dane w sklepie

- **Silnik**: kod, nazwa, liczba cylindrów. Jeden silnik może być w wielu maszynach.
- **Wariant maszyny**: marka, model, silnik, lata od–do, nr seryjny od–do, numer w bazach zewnętrznych.
- **Powiązanie**: produkt + (wariant **albo** silnik), układ, położenie (np. górny/dolny), ograniczenie lat lub numerów, źródło, status potwierdzenia.

Powiązanie z silnikiem oszczędza pracę: pompę wody przypisuje się raz do silnika i pasuje do wszystkich maszyn z tym silnikiem. Wyjątki dopisuje się do wariantu.

Katalogi z rysunkami zostają. Pole „Pasuje do” zostaje jako opis, ale przestaje decydować o dopasowaniu. Dane wprowadza się w panelu albo z pliku CSV:

```
nr_katalogowy;marka;model;silnik;rok_od;rok_do;uklad;polozenie;zrodlo
50017031;Ursus;C-330;;;;chlodzenie;gorny;dostawca
50017062;Ursus;C-330;;;;chlodzenie;dolny;dostawca
```

## Skąd wziąć dane

| Źródło | Co daje | Koszt / warunki | Ocena |
|---|---|---|---|
| Własny asortyment i wiedza sprzedawców | najpewniejsze dla Ursusa, MTZ, Zetora, T-25 | praca ludzi | **start** |
| Pliki od dostawców | numery, opisy, często „pasuje do” | do ustalenia; potrzebna zgoda na publikację | **start, równolegle** |
| Kramp API | ceny i dostępność; dokumentacji danych o maszynach nie znalazłem | konto handlowe; wg integratora ok. 500 produktów/h | zapytać opiekuna |
| TecDoc | ma osobną klasę ciągników; w 2015 r. ok. 4000 modeli (m.in. Claas, John Deere, MF, New Holland) | brak cennika; wg integratora ok. 7–15 tys. EUR rocznie dla małej firmy | **próbka przed decyzją** |
| Parts Resolve | API, także ciągniki | 49–499 GBP/mies.; nastawione na Wielką Brytanię | nie teraz |
| Kopiowanie z cudzych sklepów i katalogów | – | ryzyko prawne (prawa do baz danych) i błędy | **nie** |

Niepotwierdzone: czy TecDoc obejmuje Ursusa, MTZ i T-25, ile kosztuje oficjalnie oraz czy Kramp lub Granit udostępnią powiązania z maszynami.

## Kolejność prac

1. **Naprawa obecnego działania**: koniec fałszywych „Pasuje”, stan „Uniwersalna”, wyszukiwanie po słowach, słownik synonimów. Ma sens nawet bez reszty.
2. **Wybór maszyny**: warianty, silniki, powiązania, import CSV, wybór na stronie głównej i w nagłówku, filtr na listach, ponowne sprawdzenie w koszyku.
3. **Dane na próbę**: około 10 modeli i 5 układów (chłodzenie, filtry, hamulce, rozruch, hydraulika).
4. **Decyzja o TecDoc** na podstawie próbki i wyników próby.

Strony typu „Ursus C-360 – układ chłodzenia” warto tworzyć tylko tam, gdzie są produkty.

**Miary próby:** odsetek wyszukiwań bez wyniku, zwroty „nie pasuje”, zamówienia z wybraną maszyną, liczba zapytań o dobór.

**Główne ryzyko:** dane, nie program. Bez kogoś, kto potwierdza powiązania, wybór maszyny będzie prowadził do pustych list.

## Do decyzji

1. Czy sklep zostaje przy częściach rolniczych, czy mają dojść auta osobowe?
2. Od jakich dostawców będzie towar i czy dają pliki z danymi?
3. Kto potwierdza, że część pasuje?

## Źródła

- TecDoc: [format danych 2.7, s. 26–28](https://a.storyblok.com/f/297549/x/3a53c073f0/tecdoc-data-format_version_2-7_en_2-0-34-1.pdf), [ciągniki w TecDoc, 2015](https://www.autobiz.ie/home/tecdoc-for-tractorsnbsp), [koszty wg integratora](https://happyweb.ro/en/post/how-much-does-a-tecdoc-integration-cost-license-development-and-maintenance)
- Kramp: [wyszukiwanie po modelu](https://www.kramp.com/shop-pl/pl/model-search), [API cen](https://developer.kramp.com/product-prices-api-specification), [API dostępności](https://developer.kramp.com/product-atp-api), [limity wg integratora](https://www.tebim.pro/blog/integracja-kramp-z-prestashop-wyzwania-ograniczenia-i-rozwiazania/)
- Granit: [opis sklepu](https://www.granit-parts.eu/e/service/webshop) (tylko z wyników wyszukiwania, strona zablokowała odczyt)
- [CentrumRolnictwa.pl, C-360, układ chłodzenia](https://centrumrolnictwa.pl/k/czesci-do-maszyn-i-ciagnikow/czesci-do-ciagnikow/marki-i-serie-ciagnikow/ursus-c-360/uklad-chlodzenia/)
- [ModelMatch](http://modelmatchapp.co/for/agricultural-parts/), [Algolia](https://www.algolia.com/blog/engineering/the-right-fit-building-a-parts-intelligence-solution-for-shopify), [Parts Resolve](https://www.partsresolve.com/api-services)
- Silniki: [C-360](https://www.tractordata.com/farm-tractors/009/3/5/9356-ursus-c-360-engine.html), [C-360-3P](https://www.tractordata.com/farm-tractors/009/3/5/9357-ursus-c-360-3p-engine.html); części: [pompa C-360-3P](https://sklep-rolnicze.eu/pompa-wodna-c-360-3p-mf255-oryginal-u-1-pasek,3,75052,5718), [przewody C-330](https://sklep.mizar.com.pl/zestaw-przewodow-ukladu-chlodzenia-c-330-50007400-50017031-50017062-p-59115.html)
