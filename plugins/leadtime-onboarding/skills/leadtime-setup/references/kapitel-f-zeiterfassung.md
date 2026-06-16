# Kapitel F · Zeiterfassung (`config`)

*(Battle-tested im v1-Live-Test, Juni 2026.)*

**Wann:** nach Kapitel E. **Ziel:** das Team schnell ans Buchen gewöhnen. Zwei Teile: (1) **Ein-/Ausstempeln + Standard-Arbeitszeiten**, (2) **Zeitbuchungsziele** (die drei Tagesringe). Erst erklären, kurz **interviewen**, dann konfigurieren.

> 📺 **Film:** Zeiterfassung → https://youtu.be/RRG-ZScesDI · 📄 https://help.leadtime.de/de/articles/70 (Ein-/Ausstempeln) · https://help.leadtime.de/de/articles/73 (Zeitbuchungsziele)

## Interview
- **Stempel-Modus:** automatisch oder manuell?
- **Standard-Arbeitszeiten** (z. B. 09:00–17:00)?
- **Abrechenbares Tagesziel** (Richtwert; ggf. pro Rolle: Entwickler ~6 h, PM ~4 h, Support ~3 h)?

## 1 · Ein-/Ausstempeln + Arbeitszeiten — `PATCH /administration/basic-settings`
- **`attendanceEnabled`** (bool): **`true` = Vollständig** (Mitarbeiter stempeln aktiv ein/aus); **`false` = Vereinfacht** (Anwesenheit wird automatisch aus der Vertragsarbeitszeit berechnet).
- **`defaultTimeFrom` / `defaultTimeTo`** (ISO-8601-DateTime): Standard-Arbeitszeiten als Stempel-Voreinstellung. ⚠️ **Mit Zeitzonen-Offset** senden (z. B. `2026-06-16T09:00:00+02:00` für Europe/Berlin im Sommer), sonst verschiebt sich die angezeigte Uhrzeit.
- **`timeColorGoodPercent` / `timeColorBadPercent`** (1–100): Ampel im Teamkalender (z. B. grün ≥ 90 %, rot < 70 %; bad < good).
- **`timeTrackerAnnoyanceInMin`** (5–120): Erinnerungsintervall des Time-Trackers.
- (gleicher Endpoint: `timezone`, `brandColor`, `sprintPeriodDays/StartDay/EndDay` = „Pipeline-Zeitraum", `defaultLanguage`, `countryOfOperation`.)

## 2 · Zeitbuchungsziele (drei Tagesringe)
- **Anwesenheit** (rosa, vs. Vertragszeit) · **dokumentierte Zeit** (gelb, auf Tickets gebucht) · **abrechenbare Zeit** (grün, wertschöpfend).
- **Abrechenbares Tagesziel = pro Mitarbeiter** (kein Workspace-Default!): `PATCH /employees/{id}` `{ "chargeableHoursDayGoal": <stunden> }`. Liste der IDs via `GET /employees/grid?fieldsToReturn=id,firstName,lastName`. Einheitlich oder pro Rolle setzen (Teilzeit/Temp/Inhaber ggf. abweichend).

## Abschluss
Review-Checkpoint (Teamkalender / Mitarbeiter-Grundlagen) + Reparatur anbieten. Danach ist der **Onboarding-Kern abgeschlossen** → Empfehlungen (Mitarbeiter-Briefing-Video 194, Cheatsheet, `/leadtime-coach`, Knowledge Base + Support-Widget + YouTube-Kanal).
