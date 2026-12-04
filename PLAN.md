# Arhiv UNITWIN 2022: načrt selitve na GitHub Pages

Vir: https://unitwin2022.turistica.si (SI + EN)
Cilj: statična, dvojezična arhivska kopija na GitHub Pages, povezana z domeno na turistica.si. Nove vsebine ne bo.

## Odločitve

| Tema | Odločitev | Zakaj |
|---|---|---|
| Tehnologija | Statični HTML + en CSS. Kratka PowerShell skripta (`tools/build.ps1`) vsebino strani ovije v skupno glavo, meni in nogo. GitHub Actions jo ob vsakem mergu zgradi in objavi. | Brez Node, Pythona ali CMS. Enak pristop kot pri `doituristica/stoudio-turistica`. Meni je zapisan samo enkrat (`src/site.json`). |
| Repozitorij | [doituristica/unitwin2022](https://github.com/doituristica/unitwin2022) (javen) | |
| URL-ji | Ohranimo obstoječe poti (`/si/about-us/`, `/en/programme/` …) | Stare povezave (Google, članki, e-pošta) bodo še naprej delovale. |
| Videz | Podobna struktura: glava, logotip, meni s podmeniji, preklop SI/EN in noga | Kot ste predlagali: arhitektura ostane podobna. |
| Oznaka arhiva | Tanek pas na vrhu vsake strani: »Arhiv konference, 16.–18. maj 2022« | Obiskovalec takoj vidi, da gre za zaključen dogodek. |
| Datoteke | PDF-ji iz `/files/pages/NNN` dobijo pravo ime (npr. `files/book-of-abstracts.pdf`) | Prenos je lepši, GitHub pa jih postreže s pravim tipom datoteke. |
| Zunanji obrazci | Povezave na 123formbuilder, EasyChair in SharePoint odstranimo ali označimo kot neaktivne | Po konferenci nimajo več smisla in večinoma ne delujejo. |

## Popis strani

`SI` in `EN` sta pri vsakem razdelku ista vsebina v dveh jezikih. EN ima nekaj strani več.

| # | Veja | Strani SI | Strani EN | Opombe |
|---|---|---|---|---|
| 0 | `setup` | – | – | Ogrodje: mape, CSS, glava, meni, noga, logotip, preklop jezika, stran 404, `CNAME` |
| 1 | `page/home` | `/si` | `/en` | Ploščice in zadnje novice |
| 2 | `page/about` | about-us + 5 podstrani | about + 5 podstrani | Mreža, O konferenci, Poziv, Zakaj UP, Teme. EN »Why the University of Primorska« na izvirniku vrne 404. |
| 3 | `page/program` | research | programme | PDF-ji 641, 644, 645 (program, Book of Abstracts, navodila za moderatorje) |
| 4 | `page/phd-workshop` | doktorska-delavnica + 618 | phd-workshop + 618 | |
| 5 | ~~Oddaja / Submission~~ | – | – | **Preskočimo** (vaš predlog). Odstranimo jo iz menija. |
| 6 | ~~Registracija~~ | – | – | **Predlog: preskočimo** (obrazec in kotizacije nimajo več smisla). Potrdite. |
| 7 | `page/venue` | lokacija, cooperation, vizitka, namestitev | 268-venue, venue, accomodation, travel, info-for-participants | |
| 8 | `page/organization` | 258-news + 4 podstrani | organization + 4 podstrani | Odbori, Kontakt, Sponzorji. EN »Many thanks to our sponsors« na izvirniku vrne 404. |
| 9 | `page/partners` | covid-19-info-centre (= Partnerji) | partners- | Logotipi partnerjev prenesemo k sebi |
| 10 | `page/news` | seznam + 4 novice | seznam + 7 novic | EN ima 3 novice več (2022–2025) |
| 11 | `finish` | – | – | Preverjanje povezav, sitemap, preusmeritve za preskočene strani, končni pregled |

## Delo po vejah (za vsak razdelek)

1. Ustvarim vejo iz `main`, npr. `page/about`.
2. S stare strani preberem vsebino SI in EN ter prenesem slike in PDF-je.
3. Zgradim HTML strani na istih poteh in popravim notranje povezave.
4. Ti strani vam pokažem v predogledu (brskalnik v aplikaciji) in odprem **Pull Request** na GitHubu.
5. Vi pregledate in komentirate PR. Popravim, kar je treba, nato veje združimo (merge) v `main`.
6. GitHub Pages ob vsakem mergu samodejno objavi `main`, zato se arhiv sproti polni.

Če datoteke ne morem dobiti (npr. SharePoint ali zaščiten PDF), jo zapišem v seznam **Manjkajoče datoteke** spodaj in vas prosim zanjo.

## Objava in domena (na koncu)

1. Repozitorij → Settings → Pages → Deploy from branch `main` / root.
2. V repozitoriju datoteka `CNAME` z izbrano domeno (npr. `unitwin2022.turistica.si`).
3. Pri DNS ponudniku turistica.si dodate zapis **CNAME** `unitwin2022` → `<organizacija>.github.io`.
4. V Pages vklopite **Enforce HTTPS**.
5. Ko vse deluje na novi lokaciji, lahko staro gostovanje prekličete.

## Predpogoji na tem računalniku

- Git in GitHub CLI še nista nameščena (GitHub Desktop je). Namestitev:
  `winget install --id Git.Git -e` in `winget install --id GitHub.cli -e`
- Nato `gh auth login` (prijavite se vi; jaz gesel ne vnašam).
- Potrebna je pravica za ustvarjanje repozitorija v organizaciji.

## Manjkajoče datoteke

_(se dopolnjuje med delom)_

- Oddaja: SharePoint povezavi (predloga PPT in datoteka) ter `/files/pages/608–610`. Niso potrebne, če Oddajo preskočimo.
