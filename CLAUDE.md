# CLAUDE.md

Navodila za delo v tem repozitoriju.

## Kaj je to

Statična dvojezična (SI/EN) arhivska kopija spletne strani **7. UNESCO UNITWIN konference 2022**
(UP FTŠ Turistica, Portorož, 15.–20. maj 2022). Izvirnik <https://unitwin2022.turistica.si>
se ukinja (gostovanje 100 €/leto). Vsebina je zamrznjena.

- Repozitorij: `doituristica/unitwin2022`
- Objava: GitHub Pages prek GitHub Actions (`.github/workflows/deploy-pages.yml`)
- Cilj: domena na turistica.si (zapis CNAME), ko bo arhiv dokončan
- Sorodni projekt z enakim pristopom: `doituristica/stoudio-turistica`

## Temeljna omejitev

Na tem računalniku ni Node.js in ni Pythona. Vse orodje je PowerShell (5.1 lokalno, 7 v Actions).
Skripte v `tools/` morajo ostati **čisti ASCII**, ker PowerShell 5.1 bere `.ps1` brez BOM kot ANSI.
Posebne znake piši kot `[char]0x0161`.

## Struktura

```
src/
  layout.html          skupna predloga (glava, meni, noga) s {{OZNAKAMI}}
  site.json            meni (oba jezika), besedila vmesnika, preusmeritve
  pages/si/...         slovenske strani, vsaka kot <pot>/index.html
  pages/en/...         angleške strani
  assets/              css, pisave, slike, datoteke (PDF) - kopira se v site/assets
tools/
  build.ps1            src/ -> site/  (site/ je v .gitignore, gradi se v Actions)
  serve.ps1            lokalni predogled na :8081
  fetch-fonts.ps1      enkratni prenos pisav Montserrat + Open Sans
```

### Stran

Datoteka `src/pages/<jezik>/<pot>/index.html` se objavi na `/<jezik>/<pot>/`.
**Poti ohranjajo izvirne URL-je** (tudi čudne, npr. `/si/258-news/`, `/en/partners-/`), da stare povezave delujejo.

Na začetku vsake datoteke je metapodatkovni komentar:

```html
<!--
title: The UNESCO UNITWIN network
key: about/network
parent: news          (neobvezno; za strani, ki niso v meniju, npr. posamezne novice)
layout: home          (neobvezno; home = brez naslovnega traku, section = ploščice podstrani)
banner: /assets/img/organization/banner-contact.jpg   (neobvezno; lastna slika traku)
-->
<p>vsebina ...</p>
```

- `key` je **enak v obeh jezikih**; po njem deluje preklop SI/EN in označevanje menija.
- Notranje povezave piši absolutno od korena (`/en/about/`, `/assets/files/x.pdf`). Build jim doda base path.
- Element menija se prikaže samo, če stran obstaja (razen pri `-Draft`).

## Ukazi

```powershell
.\tools\build.ps1 -Strict    # zgradi site/ in preveri notranje povezave in preusmeritve (kot Actions)
.\tools\build.ps1 -Draft     # pokaže tudi še ne zgrajene elemente menija (sivo)
powershell -ExecutionPolicy Bypass -File tools\serve.ps1 -Port 8081
```

## Potek dela

En razdelek = ena veja (`page/<razdelek>`) = en pull request, ki ga uporabnik pregleda.
Pri vsakem razdelku prenesi vsebino SI in EN, slike v `src/assets/img/<razdelek>/`,
PDF-je v `src/assets/files/` s smiselnim imenom. Stran preveri v predogledu (oba jezika, mobilno).
`build.ps1 -Strict` mora izpisati `Internal links: OK`, sicer PR v Actions pade.
Preusmeritve starih naslovov (tudi PDF-jev `/files/pages/NNN`) so v `site.json` → `redirects`.

## Konvencije

- Dokumentacija in sporočila uporabniku v slovenščini. Commit sporočila brez šumnikov.
- Pri prenosu vsebine ohrani besedilo izvirnika; ne dodajaj nove vsebine.
- Povezave na obrazce, ki ne delujejo več (registracija, EasyChair, SharePoint), odstrani ali označi.
- Osebni e-naslovi, ki so bili javno objavljeni na izvirniku, smejo ostati, a jih ne dodajaj.
