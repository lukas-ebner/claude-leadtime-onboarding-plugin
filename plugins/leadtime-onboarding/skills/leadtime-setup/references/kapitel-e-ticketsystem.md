# Kapitel E · Ticketsystem-Customizing (`config`)

*(Battle-tested im v1-Live-Test, Juni 2026.)*

**Wann:** nachdem Projekte existieren (Kapitel D), wenn die Person mit **Ticketing** arbeitet (fast immer). **Leitgedanke (Artikel 177):** *Das System passt sich euren Workflows an – nicht umgekehrt.* Erst erklären & **interviewen**, dann konfigurieren, dann **auf die bestehenden Projekte ausrollen**.

> 📺 **Film:** Ticketsystem Customizing → https://youtu.be/bTNtuto2Op4
> 📄 **Nachlesen:** https://help.leadtime.de/de/articles/177 · Übersicht: https://help.leadtime.de/de/articles/61

## Die fünf Bausteine (so erklären)
Alles unter **Administration → Workspace Settings → Aufgabeneinstellungen**.
1. **Aufgabentypen** – die Ticket-Arten. Bündeln **Status + Custom Fields + Vorlage**. **Basis `Feature` = abrechenbar/wertschöpfend, Basis `Bug` = nicht abrechenbar** – diese Unterscheidung zieht sich durch die **ganze Abrechnung**. (Default-Typen: Feature, Management [Basis Feature], Bug.)
2. **Status** – Workflow-Phasen. Default: New, InProgress, Feedback, Resolved, Backlog, Closed. Eigene Status **basieren immer auf einem dieser 6 Basistypen** (für Auswertungen/Automatisierungen).
3. **Arbeitsaktivitäten** – bei der Zeitbuchung: *wofür* die Zeit floss. Workspace-weit, aber **pro Projekt freigeschaltet**.
4. **Custom Fields** – strukturierte Zusatzinfos statt Freitext (filter-/auswertbar).
5. **Aufgabenvorlagen** – vorstrukturierter Ticket-Text pro Typ (`templateDoc`).

## Interview (beraten, nicht erzwingen)
Mit `AskUserQuestion` (Mehrfachauswahl, branchengerechte Vorschläge anbieten, „leer = Standard"): **welche Ticket-Arten / Status / Aktivitäten / Custom Fields** fehlen über die Defaults hinaus. Ziel: zu den realen Workflows passen, nicht Vollständigkeit.

## Anlegen (verifizierte Endpunkte)
Reihenfolge wegen Abhängigkeiten: **erst Status/Aktivitäten/Felder, dann Typ** (der referenziert sie).
- **Status:** `POST /administration/task-settings/statuses` – `name`, `icon` (`:no_entry:` …), `type` ∈ `New|InProgress|Feedback|Backlog|Resolved|Closed`, `translations:[{language,name}]` (de+en).
- **Aktivität:** `POST /administration/task-settings/activities` – `name`, `translations`.
- **Custom Field:** `POST /administration/task-settings/custom-fields` – `name`, `description`, `type` ∈ `Text|Textarea|Number|Date|Checkbox|Select|MultiSelect|Currency|Url`, bei Select/MultiSelect `selectOptions:[{value,translations:[{language,name}]}]`, dazu `translations` + `translationsDescriptions`.
- **Aufgabentyp:** `POST /administration/task-settings/types` – `name`, `icon`, `type` ∈ `Feature|Bug` (= Abrechenbarkeit!), `translations`, `statuses:[ids]`, `customFields:[ids]`, `templateDoc` (HTML), `requiredFields:[]`.
- **Vorlage (`templateDoc`):** HTML mit `<h1 class="heading-base">`, `<p class="paragraph-base">` und **Editor-Platzhaltern** `<placeholder>Hinweis…</placeholder>` (Hinweise verschwinden beim Speichern).

## Verdrahten (sonst wirkt nichts!)
- Ein **neuer Status** erscheint nur dort, wo er **einem Aufgabentyp zugeordnet** ist → relevante bestehende Typen per `PATCH /administration/task-settings/types/{id}` ergänzen.
- Ein **Custom Field** erscheint nur an den Typen, denen es zugeordnet ist (z. B. „Fehlerkategorie" an Bug + Supportfall).
- **PATCH ist Feld-Merge** (nur gesendete Felder ändern sich, `templateDoc` bleibt erhalten), **aber Array-Felder ersetzen** → immer die **komplette Ziel-Liste** senden (bestehende IDs aus `GET /tasks/types` + neue).

## Auf die Projekte ausrollen
Aktivitäten & neue Aufgabentypen müssen **pro Projekt** aktiv sein:
- `PATCH /projects/{id}` mit `taskTypes:[…]` und `activities:[…]` (Array-Felder **ersetzen** → komplette Ziel-Liste senden; restliche Projektfelder bleiben).
- **Superset-Trick:** Die Gesamtmenge an Typen/Aktivitäten ist klein → auf **jedes** Projekt die **volle gewünschte Liste** setzen. Das **fügt nur hinzu, entfernt nie** etwas Reales → man muss die Ist-Arrays der Projekte nicht einzeln auslesen.
- ⚠️ `GET /projects` (Liste/Grid) gibt `taskTypes`/`activities` **nicht** zurück (`fieldsToReturn` lehnt sie ab). Einzel-`GET /projects/{id}` schon. Mit dem Superset-Trick brauchst du den Read aber nicht.

## Abschluss
**Prüf-Checkpoint:** Deep-Link Aufgabeneinstellungen + ein Projekt-Board (Test-Ticket des neuen Typs anlegen → Vorlage & Feld live sehen). **Reparatur aktiv anbieten.** Bei `Supportfall` & Co. die **Abrechenbarkeit (Feature vs. Bug) explizit bestätigen lassen** – bei Stundenabrechnung `Feature`, bei Flatrate/nicht berechnet `Bug`.

## Verifizierte Eigenheiten (Live-Test)
- Verschachtelte Bodies (z. B. `selectOptions` mit `translations`) **gehen** über `execute-action` durch (anders als der kaputte `PUT /mappings`-Fall beim Import).
- `PATCH` auf Typen und Projekte = partieller Merge, Array-Felder ersetzen.
- Basis-Typ eines Aufgabentyps = Abrechenbarkeits-Schalter (Feature/Bug).

---

## Helpdesk – E-Mails automatisch zu Tickets (`config`, **optional/überspringbar**)
Passt direkt aufs Ticketsystem: eingehende Kunden-E-Mails werden automatisch zu Tickets, Antworten gehen direkt aus dem Ticket raus (geschlossener Kreislauf), Org-Routing ordnet Mails dem richtigen Kundenprojekt zu. **Erst erklären, dann anbieten – die Person darf überspringen.** (Artikel 179.)

> 📺 **Film:** Helpdesk einrichten → https://youtu.be/CS9AB4PIGtQ · 📄 https://help.leadtime.de/de/articles/179

**Postfach verbinden – bei IMAP/SMTP per API! (verifiziert)**
- **IMAP/SMTP-Konto:** `POST /administration/email-accounts` – `email`, `displayName`, `imapsHost/imapsPort/imapsUser/imapsPassword`, `smtpHost/smtpPort/smtpUser/smtpPassword`. (Strato-Bsp.: IMAP `imap.strato.de:993`, SMTP `smtp.strato.de:465`.) Passwort nur für den Verbindungsaufbau nutzen, **nie ausgeben/speichern**.
- **Verifizieren:** `POST /administration/email-accounts/{id}/test-receiving` (IMAP) + `POST …/{id}/test-sending` (`{ "testEmailAddress": "…" }`, SMTP). ⚠️ `test-receiving` liefert beim 1. Versuch gern transient `Command failed` → einmal **wiederholen**.
- **OAuth (Google Workspace / Microsoft 365):** **nur UI** (OAuth-Flow), kein API-Weg. Dann Deeplink → E-Mail-Konten → hinzufügen.
- Immer ein **separates** Support-Postfach, nicht das persönliche.

**Helpdesk-Verhalten setzen – API:**
- `PUT /helpdesk/settings` – Workspace-Defaults: `defaultTaskTypeId` (→ **„Supportfall"**), `defaultTaskStatusId` („Neu"), `defaultTaskPriority` (Low/Normal/High), `defaultReplyBody` (HTML; Variable `<span data-type="variable" data-id="taskNumber">#…</span>`), `sendDefaultReply` (bool), `autoAssignUserId`.
- `POST /helpdesk/email-accounts/{id}/enable` (oder `PUT …/{id}/settings`) – Helpdesk **fürs Konto** anschalten.
- `PUT /helpdesk/organizations/{orgId}/settings` – pro Kunde `mode` (`onlyMembers`/`all`) + Task-Defaults + Auto-Reply.

**Was nur im UI geht (verifiziert – API kann es NICHT):**
1. ⚠️ **Workspace-Hauptschalter `isHelpdeskEnabled`** – `PUT /helpdesk/settings` lässt ihn unverändert, es gibt keinen Enable-Endpoint. **Ohne ihn zieht der Cron keine Mails.** → Person legt ihn im Helpdesk-Dialog um.
2. ⚠️ **Standard-/Routing-Zielprojekt** – `projectId` (und die Org-Domain) tauchen in **keinem** Helpdesk-API-Body auf → Projektwahl im UI.

**Vorgehen:** erklären → anbieten (überspringbar) → (IMAP) Postfach **per API** verbinden + `test-receiving`/`test-sending` → Defaults per API (Supportfall, Neu, Auto-Reply) + Konto enablen → **Person legt im UI Hauptschalter um + wählt Standardprojekt** → Test-Mail an die Adresse → Review-Checkpoint.

---

## Anschluss: Altdaten-Migration
Wenn das Ticketsystem steht, **fragen, ob früher ein anderes Ticketsystem genutzt wurde**, und anbieten, die Alt-Tickets zu migrieren (Quell-API → Schnittstelle, oder Export → Import). Eigene Anleitung: [altdaten-migration.md](altdaten-migration.md).
