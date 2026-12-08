---
name: surveyframe-bridge
description: Use when someone says "import my Qualtrics export", "bring LimeSurvey or REDCap data into surveyframe", "map Google Forms columns", "convert SurveyMonkey responses", or "use a Kobo export".
---

# Bridge platform exports into surveyframe

Use this skill after data collection on another platform. It proposes a reproducible column crosswalk, asks the researcher to approve it, then prepares responses for `read_responses()`.

If the study folder contains `STUDY_STATUS.md`, read it first. Reuse confirmed decisions and add evidence paths and unresolved issues after the task.

## Match the request

| Request | Do now | Stop when |
|---|---|---|
| "What is in this export?" | Inspect headers, metadata columns, labels, codes, multi-selects, and matrix layout | A platform profile is saved |
| "Map these columns" | Run `map_columns.R`, review every proposal with the instrument, and mark decisions | The researcher approves the crosswalk |
| "Import these responses" | Apply the approved crosswalk to a copy, preserve raw data, then use `read_responses()` | The response validation evidence is saved |
| "I don't code" | Run `surveyframe::launch_studio()`, open the response or analysis route, and guide the user to select the instrument and exported file | SurveyStudio shows the import checks and the user saves the result |

## Contract

1. Work in a new study folder. Copy the export to `raw/` without editing it and record its checksum, platform, export date, file type, and whether it contains participant data.
2. Read [references/platform-exports.md](references/platform-exports.md). Inspect the actual file because platform settings and export versions differ.
3. Run `scripts/map_columns.R --input FILE --platform PLATFORM --output bridge/crosswalk.csv`. The script proposes names only. It never confirms meaning. It exits 1 by design, because every row awaits the researcher's decision; exit 2 means it could not run, so show the error and stop. `--help` lists the arguments.
4. Compare every source column with the final surveyframe instrument. Record the item ID, stored values, labels, missing codes, multi-select handling, and any transformation. Mark each row `APPROVE`, `CHANGE`, `DROP`, or `HOLD`.
5. Stop for researcher approval. Do not import a crosswalk containing `REVIEW` or `HOLD`.
6. Use `scripts/apply_crosswalk.R RAW.csv APPROVED.csv STUDY.sframe NEW_OUTPUT_DIR` for approved CSV header mappings. For value recoding or restructuring, save a separate approved conversion script. Never change the raw export. Keep platform timestamps, response IDs, durations, consent, and quality fields available for audit even when they are not questionnaire items.
7. Read the prepared copy with `read_responses()`. Save `sframe_response_problems()`, missing columns, row counts, and conversion decisions under `evidence/`.
8. Resolve only documented data problems. Re-run the conversion and response checks from the unchanged raw export.
9. Hand the validated response object and evidence directory to `surveyframe-analyse`.

## Evidence rule

The saved output is the evidence, not the chat. Do not state a response count, missingness value, valid import, or mapping result unless it appears in a saved file under `evidence/`.

## Real failure guide

| Symptom | Cause | Fix |
|---|---|---|
| Every response fails its allowed values | The export contains labels while the instrument expects stored codes, or the reverse | Use the approved choice-set map to convert explicitly and retain the original column |
| A Likert scale is read as text | Text labels were imported without ordered codes | Map exact labels to declared stored values, then check unmapped values |
| One question becomes several columns | A multi-select or matrix question is expanded by the platform | Record the layout, map each sub-column to its item or option, and define the combination rule |
| `99` appears as a real answer | A platform or prior workflow used a sentinel for missing data | Convert only documented sentinel values to missing and save a count of changes |
| Item IDs appear in the wrong header row | A Qualtrics file contains multiple header rows | Identify the machine-name row and preserve the label rows as metadata |
| Imported rows include previews or tests | Platform metadata was dropped before filtering | Retain status and response-type columns; document exclusions before analysis |

## Not for

- Calling platform APIs, changing live surveys, or downloading data with credentials.
- Designing the instrument. Use `surveyframe-design`.
- Analysing or reporting results. Use `surveyframe-analyse`, then `surveyframe-report`.

## Common mistakes

- Editing the only copy of an export.
- Accepting similar column names as proof of meaning.
- Dropping metadata before identifying previews, duplicates, or incomplete submissions.
- Combining multi-select values with an undocumented delimiter.
- Treating synthetic examples as participant data.
- Uploading participant data to a chat or repository.

## Limits

- Export formats vary by platform version, language, question type, and export settings.
- The supplied examples are small synthetic format mimics, not official platform fixtures.
- The script reads delimited text. Convert proprietary files locally with a suitable audited tool.
- The researcher must confirm the crosswalk and all exclusions.

## Optional read-only review

Ask Codex to compare the raw headers, approved crosswalk, conversion script, and saved response checks. Tell it: "Review only. Do not edit files or participant data. Report findings with file and line references, and distinguish confirmed mapping errors from questions."
