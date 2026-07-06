---
name: note-pdf
description: "Convert handwritten notes, note PDFs, screenshots, pasted mathematical notes, or rough transcriptions into a clean LaTeX source file and a matching compiled PDF. Use when Codex needs to read user-provided notes and produce two review artifacts: a model-readable .tex file for Codex or GPT and the corresponding .pdf for the user to inspect, especially for mathematical notes, proof sketches, diagrams, formulas, and advisor-facing draft material."
---

# Note PDF

## Overview

Use this skill to turn a user-provided note into two synchronized artifacts:

- A clean `.tex` file for Codex, GPT, or another model to read.
- A compiled `.pdf` with the same basename for the user to review visually.

The TeX is the semantic artifact. It should preserve the mathematical content, uncertainty markers, page references, diagrams in textual or TikZ form when practical, and any open questions. The PDF is the review artifact. It should compile cleanly and make the transcription easy for the user to check.

## Output Contract

For an input note with a stable basename such as `section_4_3_note`, produce:

- `section_4_3_note.tex`
- `section_4_3_note.pdf`

Place the files according to local project instructions. In the draft workspace, prefer `notes/extracted/` for extracted note TeX/PDF artifacts unless the user asks for another location. Do not place generated files in a read-only reference PDF directory.

Keep the `.tex` self-contained enough that a future Codex/GPT pass can read it directly without needing the PDF. Include source provenance and uncertainty markers in the TeX body.

## Note Reading Workflow

1. Read local instructions first, especially `AGENTS.md`.
2. Identify the input source type:
   - Handwritten PDF or scanned PDF: treat page images as the source of truth.
   - Born-digital PDF: extract text when useful, but verify formulas and symbols visually.
   - Image or screenshot: inspect the image directly.
   - Pasted notes or old TeX: preserve the original mathematical intent and search for `TODO`/`todo`.
3. Produce a faithful mathematical transcription before polishing:
   - Preserve formulas, definitions, theorem statements, diagrams, labels, citations, and page references.
   - Mark uncertain OCR or handwriting as `\noteuncertain{...}`.
   - Mark missing or unreadable content as `\notegap{...}`.
   - Mark interpretation questions as `\notequestion{...}`.
4. Normalize only what is necessary for readability:
   - Keep the user's notation unless local manuscript instructions require normalization.
   - If notation is normalized, record the original notation and the replacement in a short "Normalization notes" subsection.
   - Do not silently turn a conjectural or partial derivation into a proved statement.
5. Create a clean `.tex` document:
   - Use a portable preamble.
   - Define visible macros for uncertainty and questions.
   - Prefer section structure matching the note pages.
   - Use comments sparingly; visible review notes are better than hidden comments for user review.
6. Compile the matching `.pdf`.
7. Inspect the compile log and fix TeX errors. Report remaining overfull boxes or warnings if they affect review.
8. Report both output paths and any unresolved uncertainties.

## TeX Style

Use concise, readable LaTeX. Prefer semantic prose over excessive visual reconstruction. For diagrams, choose the most useful representation:

- Use `tikz-cd` for commutative diagrams when the arrows and labels are clear.
- Use displayed equations or aligned arrays when a diagram is mostly algebraic.
- Use a visible placeholder when the diagram is ambiguous:

```tex
\notegap{The handwritten diagram on page 2 is not fully legible. The visible part appears to compare \(h_N\), \(\psi_0\), and the ordinary Albanese map.}
```

Do not invent citations, lemma numbers, or missing hypotheses. If a note references an external result without enough detail, preserve the reference as written and add `\notequestion{...}` when necessary.

## Bundled Script

Use `scripts/note_pdf_build.ps1` to compile and check a note TeX file on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File path\to\note_pdf_build.ps1 -TexPath notes\extracted\section_4_3_note.tex
```

Optional arguments:

```powershell
-OutputDir notes\extracted
-JobName section_4_3_note
-Bibliography draft\references.bib
-NoBiber
```

The script compiles the TeX to a same-basename PDF, keeps build intermediates under a nearby `build/` directory, checks missing citation keys when a bibliography is supplied, and reports unresolved `\noteuncertain`, `\notegap`, and `\notequestion` markers.

## Final Report

After using this skill, report:

- The `.tex` path and `.pdf` path.
- Whether the PDF compiled successfully.
- Remaining uncertainty, gap, or question markers.
- Any notation normalizations made from the source note.
- Any local changelog entry updated, if the workspace requires one.
