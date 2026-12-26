# DBV Alpine Ridge MX — Official Game Guide & Technical Manual (Typst)

This directory contains the living **Game Guide & Technical Manual** for **DBV Alpine Ridge MX** (`UEFNBootcampVerseProject`, **Game v0.4.0** · **Guide v0.8.0**), authored in [Typst](https://typst.app) following the editorial design system of **DBV Unreal AI** (compatible directly with **DBV Typst Editor**).

The guide is maintained in **English (`en/`)** and **Spanish (`es/`)** with two editions:
- **Developer Edition (`version=dev`)**: includes architecture notes, UEFN 44.10 constraints, Scene Graph component specs, and generated asset logs.
- **Player Edition (`version=player`)**: hides internal developer boxes for a clean player-facing manual.

## Structure

```text
dbv-unreal-ai/
├── memory.md                         # Project memory (English)
├── task.md                           # Living task tracker by phase
└── docs/
    └── manual/
        ├── main.typ                  # Master Typst document (Game v0.4.0 · Guide v0.8.0)
        ├── styles.typ                # DBV editorial palette, callouts, cards, tables, EN/ES i18n
        ├── build.ps1                 # Compiles Dev & Player PDFs into dist/
        ├── settings/
        │   └── dbv-project.toml      # DBV Typst Editor manifest
        ├── images/                   # Vector SVG diagrams & UEFN viewport captures (.png)
        ├── en/                       # English chapters (00–05, updated through Game v0.4.0)
        └── es/                       # Spanish chapters (00–05, updated through Game v0.4.0)
```

## How to Compile

```powershell
.\dbv-unreal-ai\docs\manual\build.ps1 -Lang en
.\dbv-unreal-ai\docs\manual\build.ps1 -Lang es
```

Or run Typst directly:

```bash
typst compile dbv-unreal-ai/docs/manual/main.typ dbv-unreal-ai/docs/manual/dist/Alpine-Ridge-MX-Guide-EN-Dev.pdf --input version=dev --input lang=en
typst compile dbv-unreal-ai/docs/manual/main.typ dbv-unreal-ai/docs/manual/dist/Alpine-Ridge-MX-Guide-EN-Player.pdf --input version=player --input lang=en
typst compile dbv-unreal-ai/docs/manual/main.typ dbv-unreal-ai/docs/manual/dist/Alpine-Ridge-MX-Guide-ES-Dev.pdf --input version=dev --input lang=es
typst compile dbv-unreal-ai/docs/manual/main.typ dbv-unreal-ai/docs/manual/dist/Alpine-Ridge-MX-Guide-ES-Player.pdf --input version=player --input lang=es
```
