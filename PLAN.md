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
| Oznaka arhiva | Tanek pas na vrhu vsake strani: »Arhiv konference, Portorož, 15.–20. maj 2022« | Obiskovalec takoj vidi, da gre za zaključen dogodek. |
| Datoteke | PDF-ji iz `/files/pages/NNN` dobijo pravo ime (npr. `files/book-of-abstracts.pdf`) | Prenos je lepši, GitHub pa jih postreže s pravim tipom datoteke. |
| Zunanji obrazci | Povezave na 123formbuilder, EasyChair in SharePoint odstranimo ali označimo kot neaktivne | Po konferenci nimajo več smisla in večinoma ne delujejo. |

## Popis strani

`SI` in `EN` sta pri vsakem razdelku ista vsebina v dveh jezikih. EN ima nekaj strani več.

| # | Veja | Strani SI | Strani EN | Stanje |
|---|---|---|---|---|
| 0 | `setup` | – | – | ✅ Ogrodje: CSS, glava, meni, noga, preklop jezika, stran 404 |
| 1 | `page/home` | `/si` | `/en` | ✅ PR #2 |
| 2 | `page/about` | about-us + 4 podstrani | about + 4 podstrani | ✅ PR #3. »Zakaj UP« izpuščena (404 v obeh jezikih). |
| 3 | `page/program` | research | programme | ✅ PR #4 |
| 4 | `page/phd-workshop` | doktorska-delavnica | phd-workshop | ✅ PR #5. Podstrani 618 preusmerita na glavno stran. |
| 5 | ~~Oddaja / Submission~~ | – | – | Preskočeno. Stari naslovi preusmerijo na Poziv k oddaji prispevkov. |
| 6 | ~~Registracija~~ | – | – | Preskočeno. Stari naslovi preusmerijo na O konferenci. |
| 7 | `page/venue` | lokacija, cooperation, namestitev | 268-venue, venue, accomodation, travel, info-for-participants | ✅ PR #6. Prazna »vizitka« in podvojena venue/venue preusmerita. |
| 8 | `page/organization` | 258-news + 3 podstrani | organization + 3 podstrani | ✅ PR #7. Sponzorji izpuščeni (404 v obeh jezikih). |
| 9 | `page/partners` | covid-19-info-centre (= Partnerji) | partners- | ✅ PR #8 |
| 10 | `page/news` | seznam + 4 novice | seznam + 7 novic | ✅ PR #9 |
| 11 | `finish` | – | – | Preusmeritve, sitemap, `-Strict` v Actions, navodila za domeno |

Skupaj: 47 strani (SI 21, EN 26) in 18 preusmeritev, med njimi stari naslovi PDF-jev `/files/pages/NNN`.

## Delo po vejah (za vsak razdelek)

1. Ustvarim vejo iz `main`, npr. `page/about`.
2. S stare strani preberem vsebino SI in EN ter prenesem slike in PDF-je.
3. Zgradim HTML strani na istih poteh in popravim notranje povezave.
4. Ti strani vam pokažem v predogledu (brskalnik v aplikaciji) in odprem **Pull Request** na GitHubu.
5. Vi pregledate in komentirate PR. Popravim, kar je treba, nato veje združimo (merge) v `main`.
6. GitHub Pages ob vsakem mergu samodejno objavi `main`, zato se arhiv sproti polni.

Če datoteke ne morem dobiti (npr. SharePoint ali zaščiten PDF), jo zapišem v seznam **Manjkajoče datoteke** spodaj in vas prosim zanjo.

## Objava in domena

Stran je objavljena na <https://doituristica.github.io/unitwin2022/>. Objavlja jo GitHub Actions
(Settings → Pages → Source: **GitHub Actions**), zato datoteka `CNAME` v repozitoriju ni potrebna:
domena se nastavi v nastavitvah Pages.

Predlagana domena je kar dosedanja **`unitwin2022.turistica.si`**: vse stare povezave bodo delovale
brez spremembe. Ko DNS zapis preklopite, ta naslov ne kaže več na staro gostovanje.

1. **DNS** (kdor ureja turistica.si): zapis **CNAME** `unitwin2022` → `doituristica.github.io`
   (namesto obstoječega zapisa A/CNAME za staro gostovanje).
2. **GitHub**: repozitorij → Settings → Pages → Custom domain: `unitwin2022.turistica.si` → Save.
   GitHub preveri DNS; to lahko traja nekaj minut do ene ure.
3. Ko se pojavi potrdilo, vklopite **Enforce HTTPS**.
4. Actions → »Gradnja in objava« → **Run workflow**. Gradnja sama prebere novo domeno:
   povezave izgubijo predpono `/unitwin2022`, sitemap dobi nov naslov.
5. Preverite nekaj starih povezav (npr. `/si/about-us/`, `/en/registration/`, `/files/pages/641`).
6. Ko vse deluje, staro gostovanje prekličete.

Priporočilo: v nastavitvah organizacije (Settings → Pages → Verified domains) preverite domeno
`turistica.si`, da je nihče drug ne more uporabiti za svojo stran na GitHubu.

## Predpogoji na tem računalniku

- Git in GitHub CLI (`winget install --id Git.Git -e`, `winget install --id GitHub.cli -e`), prijava z `gh auth login`.
- PowerShell 5.1 (lokalno) ali 7 (Actions). Node in Python nista potrebna.

## Manjkajoče datoteke

- Oddaja: SharePoint povezavi (predloga PPT in datoteka) ter `/files/pages/608–610`. Niso potrebne, ker je Oddaja preskočena.
- Partnerji: logotipi Pomorskega muzeja Piran, Turističnega združenja Portorož in Save Turizem (manjkajo že na izvirniku).
- Namestitev: logotipi hotelov z zunanjih strani niso preneseni (ostanejo fotografije hotelov).
