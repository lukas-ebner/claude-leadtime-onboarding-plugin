# Kapitel A–D – Kern-Setup (v1, aktiv konfiguriert)

Konkrete Umsetzung der Kern-Schritte. **Immer `action-details` lesen, bevor du schreibst** – Schemas/Pflichtfelder können sich ändern. Werte mit der Person klären, dann mit Bestätigung ausführen. IDs nie raten – per GET auflösen.

## A · Willkommen (`learn`)
Kein Setup. Kurz Oberfläche/Navigation einordnen (Hauptnavigation links, Command-Console ⌘K/Strg+K, Hilfe-Icon). Lern-Block anhängen. Dann weiter.

## B · Workspace einrichten (`config`)
Grundeinstellungen des Workspace. Der Reihe nach, jeweils aktuellen Wert lesen → Vorschlag/Frage → PATCH:

- **Grundeinstellungen:** `GET/PATCH /administration/basic-settings`
- **Firmen-Stammdaten & USt:** `GET/PATCH /administration/company-settings` (Firmenname, Adresse, USt-ID/Steuersätze). **Zuerst anbieten,** die Daten von der Firmen-Website / dem **Impressum** zu crawlen (`WebFetch`) und vorausgefüllt vorzuschlagen, statt alles abzufragen.
- **Erscheinungsbild (Farbe + Logo):** `GET/PATCH /administration/appearance-settings` – Farbschema (9 feste Werte) + Light-/Dark-Logo (**1000 × 260 px, transparent**).
- **Dokumente (Schrift, Logo, Layout):** `GET/PATCH /administration/document-settings` – Schriftart, Überschriftenstil, Titelseite/TOC + **Druckdokument-Logo** (**2000 × 520 px, weiß, Logo oben rechts 1272 × 316**) + Titelseiten-Hintergründe (820 × 600).
- **➜ Logos aufbereiten ist Teil der Aufgabe:** Claude **bietet aktiv an**, das Firmenlogo zuzuschneiden, transparent zu machen und für Dark Mode einzufärben/zu invertieren – komplette Rezepte, API-Flow (Upload → `logoId`/`documentLogoId`) und Schritt-Choreografie in **[erscheinungsbild-und-dokumente.md](erscheinungsbild-und-dokumente.md)**.
- **Feiertage:** `GET/PUT /holidays/settings` (Land/Region wählen)
- **Eigene Symbole:** optional – via `list-actions "symbol"` prüfen.

Nicht alles erzwingen: anbieten, was sinnvoll ist; **Farbe + Logo machen den größten „jetzt ist es meins"-Effekt** – daher hier besonders proaktiv sein und die Logo-Aufbereitung anbieten.

## C · Mitarbeiter anlegen (`config`, ggf. Import) — **immer ZUERST in Kapitel C, vor den Organisationen**

Ein Mitarbeiter ist mehrschichtig: Kern-Datensatz + **zeitversionierte Einträge** (je `dateFrom`) für Gehalt, Urlaub, Arbeitszeit.

**Bevor du Daten sammelst, beschreibe der Person ausführlich, was die Liste enthalten soll** (siehe `templates/mitarbeiter.csv`):
- *Pflicht:* Vorname, Nachname, E-Mail (eindeutig), Rolle.
- *Profil:* Position, Anrede (`title`), akad. Titel (`degree`), Telefon, Adresse, Geburtsdatum, Beschäftigungsart (`FullTime`/`PartTime`/`Contract`/`Temporary`/`Freelance`), Eintrittsdatum, Steuerklasse (1–6), Login ja/nein, Teams.
- *Arbeitszeit:* Wochenstunden + Arbeitstage (Mo–So) + gültig ab.
- *Gehalt:* Monats-Bruttogehalt (ganze Zahl) + gültig ab.
- *Urlaub:* Jahresanspruch (Tage) + gültig ab; **Resturlaub mitten im Jahr** über „bereits genommene Tage" und/oder „Übertrag Vorjahr".

**Anlegen pro Mitarbeiter:**
1. Bestehende prüfen: `GET /employees/grid` bzw. `GET /workspace/users`.
2. Rollen: `GET /administration/roles` → Rollenname → `roleId`. Teams → `teamIds`.
3. **Kern:** `POST /employees` — Pflicht `firstName`, `lastName`, `email`, `roleId`; optional `position`, `canLogin` (true = Login **+ automatische Einladungsmail**), `teams`. Weitere Profilfelder (Adresse, `birthDate`, `employmentMode`, `entryDate`, `incomeTaxClass` …) per `PATCH /employees/{id}`.
4. **Arbeitszeit:** `POST /employees/{id}/weekly-working-time` (`dateFrom`, `workingDays` [Mo=0…So=6, je 1/0], `weeklyWorkingHours` ≤168).
5. **Gehalt:** `POST /employees/{id}/salaries` (`dateFrom`, `salary` = Monatsbrutto, positive Ganzzahl).
6. **Urlaub:** `POST /employees/{id}/vacation-days` (`dateFrom`, `days` = Jahresanspruch). **Resturlaub:** Leadtime rechnet Rest = Anspruch − gebuchte Abwesenheiten. Für korrekten Mitten-im-Jahr-Start die bereits genommenen Tage als vergangene Abwesenheiten buchen / Übertrag berücksichtigen (mit der Person klären).

**Viele Mitarbeiter:** Kern-Datensätze per CSV-Import (Entität `Employee`) → [datenimport.md](datenimport.md); Gehalt/Urlaub/Arbeitszeit danach pro Mitarbeiter über die Endpunkte oben ergänzen.
**Einladung/Login:** `canLogin: true` verschickt die Einladung automatisch — kein UI-Handoff nötig.
**Rollen & Rechte:** `GET/POST /administration/roles`, Rechte über `/administration/roles/{id}/permissions`. Default-Rollen reichen oft.

## C · Organisationen & deren Mitglieder (`config`, Import)

**Zuerst das Datenmodell erklären** (kurz, in eigenen Worten):
- **Organisationen** = alle externen Unternehmen, mit denen ihr zu tun habt: Kunden, Leads/Interessenten, Partner, Lieferanten, Dienstleister, Wettbewerber, Behörden … (Feld `type`). Sie sind die Klammer für Projekte, Tickets, Rechnungen, Kontakthistorie.
- **Mitglieder** = Kontaktpersonen einer Organisation. Optional Zugang gewähren → **Gast-User** (Gast-Rolle, sieht **nur** Tickets/Projekte der eigenen Organisation). Sinnvoll bei enger Zusammenarbeit/viel Support.
- **Gast-User sind kostenlos** (zählen nicht als bezahlte Sitze) — ausdrücklich erwähnen.
- **Matching über den Organisationsnamen:** eine einzige Gesamtliste reicht — z. B. ein Komplett-Export aus der Kontakte-/CRM-DB (eine Zeile pro Person, Spalte „Firma/Organisation"). Leadtime führt zusammen: Organisation per Name anlegen/finden + Kontakte dranhängen.

**Anlegen / Import:**
1. Bestehende prüfen: `GET /organizations`, `GET /organizations/members`.
2. **Einzelne Organisation:** `POST /organizations` — Pflicht `name`, `type` (`Customer`/`Prospect`/`Partner`/`Supplier`/`ServiceProvider`/`Competitor`/…), `color` (Hex). Optional Adresse, USt, Rechnungs-/Dokument-Defaults. **Zuerst anbieten,** Stammdaten (+ Markenfarbe) von der **Website/Impressum** zu crawlen (`WebFetch`).
3. **Einzelnes Mitglied:** `POST /organizations/members` — Pflicht `organizationId`, `firstName`, `lastName`, `email`, `roleId` (Gast: `{workspace}_guest_`). `canLogin: true` → Einladung/Magic-Link (Gast-Zugang); `false`/weg → reiner Kontakt. Optional: `position`, `gender`, Adresse, Telefon, `birthDate`, CRM-Klassifizierung (`influenceLevel`/`attitudeLevel`/`personalityType`).
4. **Liste / Komplett-Dump importieren** → [datenimport.md](datenimport.md):
   - **Kontakt-Liste mit Firmen-Spalte** (eine Zeile pro Person) → Entität **`OrganizationMember`** mappen; die **Organisation wird automatisch per Name angelegt/gematcht** (Abhängigkeit). Vorlage `templates/kontakte.csv`. Login pro Person über Spalte steuerbar.
   - **Reine Organisations-Liste** → Entität `Organization`, Vorlage `templates/organisationen.csv`. Dedup via `customLookupFields: ["name"]`.
   - Pre-Transform-Regeln gelten (ISO-Daten etc.). Danach **Prüf-Checkpoint** (Link `…/contacts` bzw. Organisations-Übersicht) — sichten lassen.

## D · Projektstruktur (`config`)
Die internen, laufenden Projekte – sie bilden die **Abteilungen / Dauerthemen** des Betriebs ab (Marketing, Vertrieb, Entwicklung, Support, Admin …), **nicht** Kundenprojekte. Zweck: den Mitarbeiter:innen eine **Struktur geben, auf die sie Zeit buchen** können. **Erst erklären, dann beratend gemeinsam aufbauen** – nicht nur abfragen.

**Erst erklären: Was sind Wertgruppen (`valueGroup`)?** (einfache Worte, siehe Artikel 173) – sie klassifizieren, **wie ein Projekt zur Wertschöpfung beiträgt**, und zeigen in den Auswertungen, wohin die Zeit fließt:
- **A · `DirectValue`** – direkt wertschöpfend (abrechenbare Kundenprojekte)
- **B · `IndirectValue`** – indirekt wertschöpfend (interne Arbeit, die Produkt/Service besser macht: Marketing, Vertrieb, Entwicklung …)
- **C · `NonValue`** – nicht wertschöpfend, aber nötig (Administration, Orga)
- **D · `Waste`** – unproduktiv

**Beraten – möglichst alle Zeit erfassen:** Die Mitarbeiter:innen sollen angehalten werden, **alle Zeiten zu erfassen** und nahtlos zu dokumentieren, woran sie arbeiten – **auch nicht abrechenbare**. Deshalb brauchen auch laufende Tätigkeiten und interne Aktionen **Tickets (Dauertickets)**, auf die gebucht wird (z. B. Marketing → „Wöchentlicher Blogbeitrag").

**So vorgehen (Dauertickets aufbauen):**
1. Projekt-Grundeinstellungen sicherstellen: `/administration/project-settings/*` (Kategorien, Phasen, Status) – `restore-defaults` gibt schnell einen Standard.
2. Pro Abteilung ein **internes Projekt** anlegen: `POST /projects` mit `organizationId: null`, `type: "Support"`, passender `valueGroup` (meist B oder C). Pflichtfelder wie bei externen Projekten (s. u.).
3. Beratend **1–5 wichtige regelmäßige Tätigkeiten** je internem Projekt erfragen, kurz beschreiben lassen → daraus **Dauertickets** anlegen (`POST /tasks`, Pflicht: `title`, `projectId`, `typeId`, `statusId`, `priority`, `description`, `summary`, `estimatedTime`).
4. **Nach der Erstellung Review-Checkpoint:** die Tickets sichten lassen, Reparatur anbieten.

**Ziel ist nicht Vollständigkeit, sondern ein Grundstock zum Starten** – nach dem **Pareto-Prinzip** deckt das schon einen großen Teil der anfallenden Arbeit ab; der Rest wächst iterativ.

## D · Externe laufende Projekte (`config`)
Laufende Projekte für externe Kund:innen, je einer Organisation zugeordnet. Pro Kund:in mind. ein Projekt, damit Aufgaben/Zeiten/Abrechnung eine Heimat haben.

**`POST /projects` – Pflichtfelder** (IDs vorher per GET auflösen):
- `name`, `type` (`Single`|`Support`), `valueGroup` (s. o.), `description` (HTML, minimal `<p class="paragraph-base"></p>`), `guestAccess` (bool), `customFields` (`{}` erlaubt)
- `categoryId` ← `GET /projects/categories` · `statusId` ← `GET /projects/statuses`
- `users` (≥1) ← `GET /workspace/users` · `taskTypes` (≥1) ← `GET /tasks/types` · `activities` (≥1) ← `GET /administration/task-settings/activities`
- extern: `organizationId` setzen (+ `phaseId` bei `Single`); intern: `organizationId: null`

→ Folge daraus: **Task-Typen, Aktivitäten, Kategorie & Status müssen vorher existieren** (Defaults via `restore-defaults`), sonst schlägt die Projekt-Anlage mit Validierungsfehler fehl.

---
**Merke:** Aufgaben gehören immer zu einem Projekt. Status/Typen sind workspace-spezifisch – vor Nutzung laden. IDs nie als UUID zeigen, immer Namen.
