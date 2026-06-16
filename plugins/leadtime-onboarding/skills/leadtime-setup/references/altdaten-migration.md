# Altdaten-Migration aus einem früheren Ticketsystem (`config`, optional · „Freestyle")

Passt direkt an Kapitel E an: Sobald das Ticketsystem steht, **fragen, ob vorher ein anderes System genutzt wurde** (Zendesk, Freshdesk, Jira/Jira Service Mgmt, OTRS, Zammad, HubSpot Service, Trello, Asana, ein reines Mail-Postfach, eine Excel-Liste …). Wenn ja: **anbieten, die Altdaten zu migrieren, damit nichts verloren geht.** Optional – die Person kann ablehnen.

Das ist bewusst **kein starres Rezept**: Jedes Altsystem ist anders. Claude erkundet das Quellsystem (API-Doku lesen / Endpunkte testen, oder das Exportformat ansehen), baut ein Mapping, macht ein **Sample**, lässt **reviewen**, dann den **Batch**. Ehrlich zu Grenzen sein.

## Immer zuerst: Custom Field „Quell-Ticket-Nr."
Lege ein **Text-Custom-Field „Quell-Ticket-Nr."** an (`POST /administration/task-settings/custom-fields`, `type:"Text"`) und hänge es an die relevanten Aufgabentypen. Es speichert die **Fremdnummer** des alten Tickets → (1) Nachvollziehbarkeit/Rücksprung ins Altsystem, (2) **Idempotenz**: vor dem Anlegen per `GET /tasks/grid` nach der Nummer filtern → schon vorhanden? dann überspringen/aktualisieren statt doppeln (sichere Re-Runs).

## Pfad A — Altsystem hat eine API → Schnittstelle bauen
1. **Zugang:** API-Key/Basis-URL vom User holen (Token **nie ausgeben/speichern**). Quell-API erkunden (Doku, Pagination, Rate-Limits, Auth).
2. **Mapping vorbereiten** (mit der Person klären):
   - alte Queues/Gruppen → **Leadtime-Projekte** (`GET /projects`)
   - alte Status → **Task-Status** (`GET /tasks/statuses`), alte Typen → **Task-Typen** (`GET /tasks/types`), Prioritäten → `Low|Normal|High`
   - **User-Matching:** `GET /workspace/users` → Map *alte E-Mail → Leadtime-User-ID*; nicht zuordenbare → Default/Verantwortliche:r + markieren
3. **Pro Ticket** (`POST /tasks`): `title`, `projectId`, `typeId`, `statusId`, `priority`, `description` (alter Body als HTML), `summary`, `estimatedTime`, `assignedToId` (aus Matching), `customFields:[{fieldId: <Quell-Ticket-Nr>, value:"<alteId>"}]`.
   - **Historisches Erstelldatum:** `execute-action` Parameter `customNow` (ISO) setzt `createdAt` — nur mit `PublicApi.allowImposterMode`; sonst Datum sichtbar in die Beschreibung schreiben.
   - **Kommentare/Verlauf** aus dem Altsystem holen → `POST /tasks/{id}/comments`. Original-**Autor + Datum** in den Kommentartext schreiben (Kommentare entstehen technisch unter dem API-User; mit `imposterUserId` als andere Person, falls Recht vorhanden).
   - **Anhänge:** `POST /workspace/upload` (echte Bytes) → im Body/Kommentar referenzieren.
4. **Sample → Review → Batch:** erst 1–2 Tickets migrieren, In-App zeigen, dann den Rest (paginiert, Rate-Limits beachten, Fortschritt loggen).

## Pfad B — strukturierter Export (Excel/CSV/JSON)
Wenn keine API, aber ein Export existiert:
- Daten **vorab aufbereiten** (ISO-Daten, Status/Typ/Prio gemappt, Spalte **Quell-Ticket-Nr.**, Assignee-**E-Mail** fürs Matching, Projekt-Zuordnung) – Regeln wie in [datenimport.md](datenimport.md).
- Entweder die **native imports-management-Pipeline** (Entitäten `Task`, `TaskComment`) oder **programmatisch** `POST /tasks` + `POST /tasks/{id}/comments` (mehr Kontrolle, v. a. für Kommentar-Verläufe).
- Ziel **„nichts geht verloren"**: unmappbare Felder in Beschreibung oder weitere Custom Fields packen.

## Grundsätze
- **Quell-Ticket-Nr.-Feld** immer mitführen (Dedup + Rücksprung).
- **Sample zuerst**, dann Batch; **Review-Checkpoint** + Reparatur-Angebot.
- Ehrlich zu Grenzen: exakte Timestamps/Autorschaft nur mit Imposter-Recht; Anhänge/Inline-Bilder ggf. eingeschränkt; Rate-Limits.
- Quell-Zugangsdaten **nie** ausgeben/in Skill/Memory speichern.

Verwandt: [datenimport.md](datenimport.md) (Pre-Transform-Regeln, Pipeline), [kapitel-e-ticketsystem.md](kapitel-e-ticketsystem.md) (Typen/Status/Custom Fields).
