#!/usr/bin/env bash
#
# sync-onboarding-steps.sh
# -------------------------
# Generiert assets/onboarding-steps.json aus der Gleap-Onboarding-Collection.
#
# Quelle der Wahrheit ist die Help-Center-Collection "Leadtime Video Tutorials":
# Reihenfolge, docIds, Titel und das eingebettete Onboarding-Video (youtube-Node)
# kommen direkt aus den Artikeln. Nur skills/leadtime-setup/assets/chapter-overlay.json
# (docId -> Kapitel + Typ) ist handgepflegt.
#
# Ausfuehren wenn sich Videos/Reihenfolge im Help-Center aendern:
#   bash skills/leadtime-setup/scripts/sync-onboarding-steps.sh
#
# Voraussetzung: Zugriff auf die Gleap-API. Standardmaessig wird der Wrapper aus dem
# leadtime-gleap-docs Skill genutzt (kümmert sich um Auth + Project-Header). Im
# Plugin-/CI-Kontext stattdessen GLEAP_API auf den dortigen Gleap-Client setzen.
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
COLL="${LEADTIME_ONBOARDING_COLLECTION:-698b07684e136f284e67cb47}"
GLEAP_API="${GLEAP_API:-$HOME/.claude/skills/leadtime-gleap-docs/scripts/gleap-api.sh}"
OVERLAY="$HERE/assets/chapter-overlay.json"
OUT="$HERE/assets/onboarding-steps.json"

if [ ! -f "$GLEAP_API" ]; then
  echo "FEHLER: Gleap-API-Wrapper nicht gefunden: $GLEAP_API" >&2
  echo "Setze GLEAP_API=/pfad/zu/gleap-api.sh (oder installiere leadtime-gleap-docs)." >&2
  exit 1
fi

bash "$GLEAP_API" GET "/helpcenter/collections/$COLL/articles" --raw \
| jq --slurpfile ov "$OVERLAY" '
    ($ov[0]) as $o
    | to_entries
    | map(
        .key as $i | .value as $a
        | ($a.content.de | [.. | objects? | select(.type=="youtube") | .attrs] | first) as $yt
        | ($o[($a.docId|tostring)] // {chapter:"Z",type:"learn",core:false}) as $m
        | {
            order:      ($i + 1),
            chapter:    $m.chapter,
            type:       $m.type,
            core:       ($m.core // false),
            import:     ($m.import // false),
            docId:      $a.docId,
            title:      $a.title.de,
            videoUrl:   ($yt.src // null),
            videoStart: ($yt.start // 0),
            articleUrl: "https://help.leadtime.de/de/articles/\($a.docId)"
          }
      )
  ' > "$OUT"

echo "OK: $OUT ($(jq length "$OUT") Schritte, $(jq '[.[]|select(.videoUrl)]|length' "$OUT") mit Video)"
