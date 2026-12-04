# 7. UNESCO UNITWIN konferenca 2022 – arhiv

Statična dvojezična (SI/EN) arhivska kopija spletne strani
**7th UNESCO UNITWIN Conference 2022: World Heritage and Tourism Innovation**
(Portorož, 15.–20. maj 2022), ki jo je organizirala UP Fakulteta za turistične študije – Turistica.

Izvirnik: <https://unitwin2022.turistica.si> (gostovanje se ukinja).
Vsebina je zamrznjena – to je arhiv, ne živa stran.

Objava: <https://doituristica.github.io/unitwin2022/> (navodila za domeno so v [PLAN.md](PLAN.md#objava-in-domena)).

## Kako deluje

- `src/` – vsebina strani (HTML odlomki) in skupna predloga.
- `tools/build.ps1` – sestavi celotno stran v mapo `site/`.
- Ob vsakem pushu na `main` GitHub Actions zažene gradnjo in objavi `site/` na GitHub Pages.

Podrobnosti so v [CLAUDE.md](CLAUDE.md), načrt dela pa v [PLAN.md](PLAN.md).

## Lokalni predogled

```powershell
.\tools\build.ps1 -Strict
powershell -ExecutionPolicy Bypass -File tools\serve.ps1 -Port 8081
```

Nato odprite <http://localhost:8081/>.

`-Strict` ustavi gradnjo tudi pri povezavi na stran, ki ne obstaja; tako gradi tudi GitHub Actions.
