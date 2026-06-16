# Ablauf & Phasen

Tiefe zur Steuerung des Onboardings. Geladen vom Dirigenten (`SKILL.md`) bei Bedarf.

## Phase 0 – Verbinden & Ist-Zustand erkennen

Nie annehmen, immer prüfen. Vor irgendeiner Konfiguration den realen Zustand laden (alles per MCP, `action-details` vor jedem Aufruf):

- `GET /account/info` – wer ist eingeloggt (Name für die Begrüßung).
- `GET /workspace/details` – `companyName`, `domain`, `workspaceLanguage`, Logo **und die aktiven Module**: `features` (z. B. `API`, `HELPDESK`, `AGENT`), `isHelpdeskEnabled`, `attendanceEnabled`. → zeigt, welche Modul-Kapitel überhaupt relevant sind.
- `GET /organizations?page=1&pageSize=1` → Feld `total` = Anzahl Organisationen.
- `GET /projects?page=1&pageSize=1` → Feld `total` = Anzahl Projekte.
- `GET /workspace/users` – bestehende Mitarbeiter:innen.
- *(optional)* `GET /administration/subscription-status` – Plan/Abo. **Kann 403 liefern** (Scope) → bei Fehler überspringen, nicht darauf verlassen.

Daraus ableiten: **frischer** vs. **teil-eingerichteter** Workspace (z. B. „154 Organisationen, 103 Projekte" ⇒ schon befüllt ⇒ erledigte Schritte überspringen, nicht blind neu anlegen). Ergebnis in 1–2 Sätzen zusammenfassen ("Hallo {Name}, dein Workspace *{Name}* ist noch leer – wir richten ihn jetzt gemeinsam ein.").

## Phase 1 – Kurzes Interview

Ziel: möglichst wenige Rückfragen, dann ein passender Fahrplan. Mit `AskUserQuestion` (gebündelt) klären:

- **Art des Betriebs** (Agentur, Beratung, Dienstleister …) – nur für Tonfall/Beispiele.
- **Relevante Module** (Mehrfachauswahl, mit den `features` aus Phase 0 vorbelegen) → schaltet `core: false`-Kapitel frei:
  - Ticketing & Helpdesk → Kapitel **E**
  - Zeiterfassung & Abwesenheiten → Kapitel **F**
  - Gastnutzer/Kundenzugänge → Kapitel **G**
  - Planung & Durchsatz → Kapitel **H**
  - Abrechnung & Rechnungen → Kapitel **I**
  - Auswertung (Insights/Dashboards) → Kapitel **J**
  - Produkte & Vertrieb → Kapitel **K**
  - Einzelprojekte (Angebot→Abnahme) → Kapitel **L**, Support-Modell → **M**
- **Daten zum Import** (Mehrfachauswahl): Mitarbeiter, Organisationen/Kontakte, Produkte – oder "fange leer an".

Kapitel **A–D** (`core: true`) laufen immer. v1 konfiguriert **A–D + Importe** aktiv; freigeschaltete Modul-Kapitel werden als geführter Video-Walkthrough angeboten (Typ `learn`), bis sie in späteren Versionen aktiv konfiguriert werden.

## Schritt-Schleife

`assets/onboarding-steps.json` nach `order` durchgehen, Schritte überspringen, deren Kapitel im Interview nicht gewählt wurde (außer `core`). Pro Schritt:

1. Ein Satz: was passiert jetzt / warum.
2. `type: config` → umsetzen (siehe [kapitel-a-d.md](kapitel-a-d.md) / [datenimport.md](datenimport.md)), **vor jedem Schreibvorgang bestätigen**.
   `type: learn` → in 2–4 Sätzen erklären, optional Demo anbieten.
3. **Lern-Block** anhängen (Film + Nachlesen, Werte aus der JSON).
4. Fragen, ob alles passt → nächster Schritt.

## Fortschritts-Tracking

**Primär – „Onboarding"-Projekt im Workspace:** Zu Beginn ein Projekt namens "Onboarding" anlegen (`POST /projects`; vorher `action-details` für Pflichtfelder/Status/Typ – braucht u. a. Kategorie, Status, Task-Typen, Aktivitäten). Pro relevantem Schritt eine Aufgabe anlegen (Titel = Schritt-Titel). Nach Erledigung Status auf geschlossen setzen. So sieht die Person ihren Fortschritt direkt im Produkt – zugleich eine kleine Live-Demo.

**Fallback – lokal:** Wenn das Projekt nicht angelegt werden kann, eine `leadtime-setup-fortschritt.md` im Arbeitsverzeichnis führen (Checkliste mit `[x]`/`[ ]`).

**Wiedereinstieg:** Immer zuerst Phase 0 neu laufen lassen, mit dem Tracking abgleichen, schon erledigte Schritte überspringen ("Mitarbeiter sind schon angelegt – weiter mit …").

## Handoff-Regeln (API wo möglich, UI wo nötig)

Existiert für einen Schritt kein passender Endpunkt (per `list-actions`/`action-details` geprüft), dann nicht improvisieren, sondern:

1. Den genauen App-Deeplink über `leadtime-get-urls` holen (nie raten).
2. Knapp anweisen, was dort zu tun ist.
3. Auf Bestätigung warten, dann weiter.

Typische UI-Handoffs: Nutzer einladen, E-Mail-Postfach für Helpdesk verbinden, Stripe/Zahlungen aktivieren.
