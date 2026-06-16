# Erscheinungsbild & Dokumente – Branding inkl. Logo-Aufbereitung

Teil von **Kapitel A (Workspace einrichten)**. Hier macht das Branding den größten „jetzt ist es **meins**"-Effekt – aber Logos müssen oft erst aufbereitet werden. **Claude bietet das aktiv an und macht es** (zuschneiden, transparent machen, einfärben), statt es der Person zu überlassen.

Originale: [Erscheinungsbild (Art. 10)](https://help.leadtime.de/de/articles/10) · [Dokumente (Art. 12)](https://help.leadtime.de/de/articles/12)

---

## 1 · Erscheinungsbild (`/administration/appearance-settings`)

Steuert, wie der **Workspace selbst** aussieht (Oberfläche). Felder (GET zeigt Ist-Zustand, PATCH ändert):

- **`mainWorkspaceColor`** – Akzentfarbe der Oberfläche (Navigation, Buttons, aktive Zustände). **Feste Auswahl**, kein freies Hex: `DEFAULT`, `BLACK`, `RED`, `ROSE`, `MAGENTA`, `GREEN`, `BLUE`, `YELLOW`, `VIOLET`. → Wenn wir die Firmen-Website/Impressum gecrawlt haben, die **Markenfarbe daraus ableiten** und das **nächstliegende Schema vorschlagen**.
- **`logoId`** – Logo für **Light Mode** (Standard-Logo).
- **`logoDarkThemeId`** – Logo für **Dark Mode**.
- Logo erscheint **oben links** über der Navigation. Ohne eigenes Logo passt sich das Leadtime-Logo an die Farbe an.

### Logo-Spezifikation (Workspace)
- **Format: PNG mit transparentem Hintergrund.**
- **Ideale Größe: 1000 × 260 px** (Seitenverhältnis ~3,85 : 1, quer).
- **Zwei Varianten nötig:**
  - **Light** – Originalfarben auf Transparenz (für helle Oberfläche).
  - **Dark** – falls das Logo dunkel ist (dunkle Schrift/Marke), wäre es auf dunklem Grund unsichtbar → **helle/invertierte Version** erzeugen. Bei rein hellem Logo umgekehrt.

---

## 2 · Dokumente (`/administration/document-settings`)

Steuert das Aussehen **aller von Leadtime erzeugten Dokumente** (Briefe, Rechnungen, Angebote, Pflichtenhefte). Felder:

- **`documentFont`** – `Inter` (Default), `Degular`, `Roboto`, `Arimo`, `Open Sans`, `PT Sans`, `Oswald`, `EB Garamond`, `Permanent Marker`, `IBM Plex Mono`.
- **`documentLogoId`** – **Logo für Druckdokumente** (eigenes Layout, s. u.).
- **`projectDocumentTitlePage`** (bool) – Titelseite einschließen · **`projectDocumentEnableToc`** (bool) – Inhaltsverzeichnis.
- **`projectDocumentHeadingStyle`** – `Normal` (ohne Nummern) · `Sequential` (1., 1.1., 1.1.1.) · `SequentialFromSecondLevel` (oberste Ebene ohne Nummer) · `SequentialWithParagraphs` (§ 1., § 1.1. – für Verträge).
- **`specificationBackgroundId` / `estimateBackgroundId` / `customEditorBackgroundId`** – Titelseiten-Hintergründe, **empfohlen 820 × 600 px** (PNG/JPG/SVG).
- **`documentLanguage`** (`de`/`en`), **`offerTexts`** (Standard-Intro/Outro je Sprache).
- Tipp: **„Preview document settings"** in der UI lädt ein Testdokument zur Kontrolle.

### Logo-Spezifikation (Druckdokument)
Anderes Layout als das Workspace-Logo – ein **Briefkopf-Bild**:
- **Maße: 2000 × 520 px**, **weiße Fläche** (kein transparenter Hintergrund – es ist Briefpapier).
- **Logo steht oben rechts**, in einem Feld von **1272 × 316 px**, bündig an der **oberen rechten Ecke** (Rest der Fläche bleibt weiß für den Briefinhalt). Der seitliche/obere Abstand ist nach Geschmack anpassbar; Standard = bündig (Offset 0).

---

## 3 · Logo aufbereiten – so geht Claude vor

**Immer zuerst das Quell-Logo ansehen** (Datei mit dem Read-Tool öffnen), um zu entscheiden: Hintergrund vorhanden? Logo hell oder dunkel? Quer oder hoch? Mehrfarbig oder einfarbig? Auflösung ausreichend (nicht hochskalieren, wenn das Original kleiner als die Zielgröße ist – lieber besseres Original erbitten)?

Werkzeuge: für **SVG-Quellen** `rsvg-convert` (librsvg) – rendert verlustfrei in jede Größe; sonst **ImageMagick** (`magick`/`convert`); Fallback **Python + Pillow** (Compositing). Vorher prüfen, was da ist: `command -v rsvg-convert magick`, `python3 -c "import PIL"`. Fehlt alles, der Person die Zielmaße nennen und um eine fertige Datei bitten.

> 💡 **Liegt das Logo als SVG vor (Idealfall):** Dark-Variante **über die Quellfarben** machen, nicht rastern/invertieren. Im SVG die dunkle Text-/Linienfarbe auf Weiß setzen (`sed 's/#0C111D/#FFFFFF/g' logo.svg > logo-dark.svg`) und den **Marken-Akzent (z. B. Grün) behalten** – ergibt eine saubere, markentreue Dark-Version. Dann mit `rsvg-convert -w 1000 -h 260 logo.svg -o logo-light.png` (bzw. `logo-dark.svg`) rendern (Hintergrund standardmäßig transparent). Das Druck-Logo direkt aus der SVG in Zielhöhe rendern (`rsvg-convert -h 316 logo.svg -o fit.png`) und mit Pillow auf die weiße 2000×520-Fläche oben rechts setzen.

### a) Hintergrund transparent machen (für Workspace-Logo)
Sicherste Methode ist **Flood-Fill von den Ecken** (entfernt nur den zusammenhängenden Rand, lässt Weiß *innerhalb* des Logos stehen):
```bash
magick logo.png -fuzz 12% -fill none \
  -draw "alpha 0,0 floodfill" -draw "alpha 0,%[fx:h-1] floodfill" \
  -draw "alpha %[fx:w-1],0 floodfill" -draw "alpha %[fx:w-1],%[fx:h-1] floodfill" \
  logo-transparent.png
```
Nur wenn das Logo garantiert keine inneren weißen Flächen hat, reicht `-fuzz 12% -transparent white`.

### b) Auf 1000 × 260 bringen (Seitenverhältnis halten, transparent auffüllen, nicht hochskalieren)
```bash
magick logo-transparent.png -resize 1000x260\> \
  -background none -gravity center -extent 1000x260 logo-light-1000x260.png
```
(`\>` = nur verkleinern. `-gravity center` mittig; alternativ `west` = linksbündig.)

### c) Dark-Mode-Variante erzeugen
- **Einfarbig dunkles Logo → in Weiß umfärben** (Alpha bleibt erhalten):
  ```bash
  magick logo-light-1000x260.png -channel RGB -evaluate set 100% logo-dark-1000x260.png
  ```
- **Farbiges/komplexes Logo → Farben invertieren** (Helligkeit dreht, Farbton bleibt grob):
  ```bash
  magick logo-light-1000x260.png -channel RGB -negate logo-dark-1000x260.png
  ```
- Im Zweifel **beide** erzeugen und der Person zur Wahl zeigen. Helles Logo braucht ggf. gar keine Dark-Variante (gleiche Datei nutzen).

### d) Druckdokument-Logo (2000 × 520, Logo oben rechts 1272 × 316)
```bash
# Logo in 1272x316 einpassen (Seitenverhältnis halten)
magick logo.png -resize 1272x316\> logo-fit.png
# Auf weiße 2000x520-Fläche oben rechts setzen (Offset +0+0 = bündig; z.B. +60+60 für Rand)
magick -size 2000x520 xc:white logo-fit.png -gravity northeast -geometry +0+0 -composite doc-logo-2000x520.png
```

### Pillow-Fallback (wenn kein ImageMagick)
```python
from PIL import Image
src = Image.open("logo.png").convert("RGBA")
# weißen Rand transparent (einfacher Schwellwert; floodfill ggf. via ImageDraw)
px = src.getdata(); src.putdata([(r,g,b,0) if r>240 and g>240 and b>240 else (r,g,b,a) for r,g,b,a in px])
# 1000x260, AR halten, transparent zentrieren
logo = src.copy(); logo.thumbnail((1000,260))
canvas = Image.new("RGBA",(1000,260),(0,0,0,0))
canvas.paste(logo,((1000-logo.width)//2,(260-logo.height)//2),logo)
canvas.save("logo-light-1000x260.png")
# Druckdokument 2000x520 weiß, Logo oben rechts in 1272x316
doc = Image.new("RGB",(2000,520),"white"); fit = src.copy(); fit.thumbnail((1272,316))
doc.paste(fit,(2000-fit.width,0),fit); doc.save("doc-logo-2000x520.png")
```

---

## 4 · Hochladen & setzen (API-Flow)

1. **Aufbereitete Datei hochladen:** `POST /workspace/upload` (multipart, Feld `file`, optional `type:"logo"`) → liefert `{ id, url, … }`. **Nie vom Modell getippte base64** verwenden (große Binär-Strings korrumpieren → kaputtes Bild). **Welcher Upload-Weg geht, hängt vom Session-Typ ab (Entscheidung):**

   | Session-Typ | Upload-Weg |
   |---|---|
   | **Agent-Session** (Leadtime-Agent) | `leadtime-get-direct-api-credential` → `curl -F "file=@logo.png" {base}/workspace/upload` (echte Bytes; Token nie ausgeben). Auch Basic-Mode-Tokens dürfen `/workspace/upload`. |
   | **Cowork** (Datei als Anhang) | `execute-action` mit `files:[…]` aus den **Laufzeit-Bytes** des Anhangs. |
   | **Plain MCP / Claude Code** (lokale Datei, kein Agent-Credential) | Kein zuverlässiger API-Upload → **Hand-off:** fertige PNGs an die Person geben + Deep-Link `…/administration/workspace-settings/` (Tabs *Appearance* / *Documents*), sie zieht die Dateien rein. **Farbe/Schrift/Layout trotzdem per API setzen.** |

   > Empirisch (Live-Test, Juni 2026): In der **Claude-Code/OAuth-Session ist `leadtime-get-direct-api-credential` gesperrt** → Logo-Upload dort per Hand-off; `mainWorkspaceColor`, `documentFont` & Layout-Flags laufen weiter zuverlässig per `PATCH`.
2. **Erscheinungsbild setzen:** `PATCH /administration/appearance-settings` `{ "mainWorkspaceColor":"…", "logoId":"<id>", "logoDarkThemeId":"<id>" }`.
3. **Dokument-Logo setzen:** `PATCH /administration/document-settings` `{ "documentLogoId":"<id>", "documentFont":"…", … }`.
4. **Prüf-Checkpoint:** Ergebnis vorzeigen (die erzeugten PNGs + Vorschau) und In-App-Link `…/administration/workspace-settings/basic` geben; bei Bedarf Variante neu erzeugen/umfärben. Erst nach „passt" weiter.

---

## 5 · Schritt-Choreografie (so führt der Skill durch)

1. Erklären, was Erscheinungsbild vs. Dokumente unterscheidet (Oberfläche vs. erzeugte Dokumente).
2. **Farbschema** vorschlagen (aus Markenfarbe abgeleitet) → bestätigen → PATCH.
3. **Logo anfragen** („Schick mir euer Logo, am besten als PNG/SVG in hoher Auflösung") → ansehen → Light- & Dark-Variante (1000×260, transparent) erzeugen, **zeigen** → bestätigen → Upload + PATCH.
4. **Schriftart** + Titelseite/Inhaltsverzeichnis/Überschriftenstil für Dokumente klären → PATCH.
5. **Druckdokument-Logo** (2000×520, oben rechts) erzeugen, zeigen → Upload + `documentLogoId`.
6. Optional Titelseiten-Hintergründe (820×600).
7. Prüf-Checkpoint, dann weiter.
