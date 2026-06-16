# Datenimport – native imports-management-Pipeline

*(Battle-tested im v1-Live-Test mit einer echten 25-Mitarbeiter-Liste.)*

Leadtime hat eine eigene Import-Maschine (KI-Mapping, Dry-Run, Execute). Entitäten: `Employee`, `Organization`, `OrganizationMember`, `Project`, `Task`, `TaskComment`. Der **Employee-Import deckt sehr viel ab**: Profil, Adresse, Eintritt/Austritt, Beschäftigungsart, Steuerklasse, Gehalt, Jahresurlaub + bereits genommen, Bank (IBAN/BIC), Krankenkasse, SV-Nr.

## Goldene Regel: CSV VOR dem Upload passend machen — nicht per PUT nachmappen
Die KI-Zuordnung aus dem Upload ist gut und wird gespeichert. **Korrigiere lieber die CSV und lade neu hoch, statt per `PUT /mappings` nachzubessern.** Der PUT mit verschachteltem Body kommt über den MCP-`execute-action` **nicht durch** und löscht dabei die vorhandenen Mappings (→ leerer Import, 0 Zeilen). Flache Bodies (PATCH/POST mit einfachem Objekt) funktionieren; verschachtelte nicht.

### Pflicht-Vorverarbeitung der CSV (sonst stille Fehler!)
- **Datum → ISO `YYYY-MM-DD`.** Der Importer liest `DD.MM.YYYY` als **MM.DD** → Eintrittsdaten verschoben (`01.04.2015`→4. Jan), Geburtstage mit Tag > 12 werden **verworfen**. Immer vorher konvertieren.
- **Urlaub: „bereits genommen", nicht „Rest".** Zielfeld ist `vacationsUsedAlreadyThisYear`. Hat die Liste „Resturlaub", neue Spalte rechnen: `genommen = Jahresanspruch − Rest`.
- **Beschäftigungsart → Leadtime-Enum** (`FullTime`/`PartTime`/`Contract`/`Temporary`/`Freelance`); sonst rät die KI falsch (z. B. „Part-time" → FullTime).
- **Rollen-Spalte ergänzen.** ⚠️ **Ohne Rollen-Mapping vergibt der Import `Root` (Vollzugriff) an ALLE!** Entweder Rolle je Person in die CSV, oder Rollen nach dem Import per PATCH setzen (s. u.).

## Ablauf (verifiziert)
1. **Upload:** `execute-action` `POST /imports-management/upload` mit `files:[{ data:<base64>, filename, mimetype:"text/csv", fieldName:"file" }]`. (Funktioniert über MCP ✓.) Antwort: `importId`, `columns` (mit UUIDs), KI-`mappings`, `sampleRows`.
   - ⚠️ **Base64 muss aus der echten Datei kommen** (Cowork-Anhang / Laufzeit-Datei-Read) — **nie vom Modell von Hand getippt** (große Strings werden dabei verfälscht → `CSV cannot be parsed`).
   - **Code-/Agent-Session:** robust per `curl -F "file=@datei.csv"` mit Token aus `leadtime-get-direct-api-credential` (nur in Agent-Sessions). Token nicht ausgeben.
2. **Review:** `GET /imports-management/{importId}` — KI-Zuordnung verständlich zeigen, auf die obigen Fallen prüfen.
3. **Dry-Run:** `POST /{importId}/dry-run` — Vorschau (schreibt nichts): `summary` (willCreate/Update/Skip/errors). Zusammenfassen.
4. **Execute** (erst nach ausdrücklichem OK): `POST /{importId}/execute` — asynchron. Status pollen: `GET /{importId}` → `status` = Completed, `totalCreatedEntities` …
5. **Verify:** Anzahl (`GET /workspace/users`), 1–2 Datensätze stichprobenartig (`GET /employees/{id}`).
6. **Sichten lassen (Pflicht):** der Person den In-App-Link geben (via `leadtime-get-urls`, Mitarbeiter = `…/our-company/staff`) und um Kontrolle/Korrektur bitten — **bevor** die nächste Phase startet.

## Nacharbeiten nach dem Employee-Import (wichtig!)
Der Import setzt **nicht alles** korrekt — danach pro Mitarbeiter via MCP (flache Bodies → funktionieren):
- **Rolle korrigieren** (wenn keine Rollen-Spalte): `PATCH /employees/{id}` `{"roleId":"…"}` — sonst bleibt **Root**.
- **Wochenarbeitszeit:** Import setzt Default **40 h Mo–Fr** und übernimmt die CSV-Stunden NICHT → `POST /employees/{id}/weekly-working-time` (`dateFrom`, `workingDays`, `weeklyWorkingHours`).
- **Beschäftigungsart** (Teilzeit) ist nicht per PATCH änderbar → am besten schon in der CSV als korrektes Enum liefern.

## Regeln
- **Nie ohne Dry-Run + ausdrückliche Bestätigung `execute`.**
- Mehrere Entitäten nacheinander (je ein vollständiger Durchlauf).
- Vor Organisations-Importen Bestehende laden, Dubletten benennen.
- `GET /imports-management/grid` beim Wiedereinstieg, um Doppel-Importe zu vermeiden.

## Bekannte Produkt-/MCP-Schwächen (für Leadtime zu fixen)
1. **Datums-Parser** liest `DD.MM.YYYY` als MM.DD → stille Korruption. (Workaround: ISO in CSV.)
2. **Unmapped `roleId` → `Root`** als Default (sicherheitskritisch). (Workaround: Rollen-Spalte oder PATCH.)
3. **`Weekly Working Hours`** wird vom Employee-Import nicht übernommen (Default 40 h Mo–Fr).
4. **`execute-action` verliert verschachtelte JSON-Bodies** → `PUT /mappings` unbrauchbar über MCP. (Workaround: CSV vorab korrigieren.)
