---
name: surveyframe-bridge
description: Use when someone says "what is in this export", "import my Qualtrics export", "bring LimeSurvey or REDCap data into surveyframe", "map Google Forms columns", "convert SurveyMonkey responses" or "use a Kobo export".
---

# Bridge platform exports into surveyframe

## Read first

- Read this whole file before acting, and follow it step by step.
- Real data only. Never simulate, mock or invent responses, datasets, results, papers, OpenAlex records, scales or items.
- With no real responses, stop after the questionnaire and the analysis plan.
- The researcher decides. They mark each paper, approve each draft and choose each option. You suggest, with a 1-line reason.
- In Google Colab, keep the whole study folder in Google Drive and say where it is saved.
- Do 1 step per reply and stop where the skill says.

Use this skill after data collection on another platform. It proposes a reproducible column crosswalk, asks the researcher to approve it, then prepares responses for `read_responses()`.

If the study folder contains `STUDY_STATUS.md`, read it first. Reuse confirmed decisions and add evidence paths and unresolved issues after the task.

## Real data only

This rule comes before every other instruction in this skill.

- Never generate, simulate, mock or fabricate survey responses, respondents, datasets, results or evidence files, in any language or tool. Never write code that does so, even for a "test", a "demo", an "end-to-end run" or a fallback when a step fails.
- When a study has no real responses yet, stop after the questionnaire and the analysis plan. Say that real responses are needed, and name the next real step: field the survey, then bring back the export.
- Never invent papers, authors, DOIs, OpenAlex IDs, scales or items, including as a fallback when a search fails or is rate limited. Save what the search returned and report the shortfall.
- If the user asks for invented data, decline in 1 sentence and offer the next real step instead.
- Work only on an export the researcher supplies from a real data collection. Never write an export, and never copy or extend the repository's test fixtures.

## Match the request

| Request | Do now | Stop when |
|---|---|---|
| "What is in this export?" | Inspect headers, metadata columns, labels, codes, multi-selects and matrix layout | The platform profile is saved to `bridge/platform-profile.md`. A chat summary alone does not meet this stop |
| "Map these columns" | Run `map_columns.R`, review every proposal with the instrument and mark decisions | The researcher approves the crosswalk |
| "Import these responses" | Apply the approved crosswalk to a copy, preserve raw data, then use `read_responses()` | The response validation evidence is saved |
| "I don't code" | Run `surveyframe::launch_studio()`, open the response or analysis route and guide the user to open the instrument first, then select the exported file | SurveyStudio shows the import checks and the user saves the result. If no questionnaire is open, stop and ask for the `.sframe` file, because the Responses screen accepts responses only for an open questionnaire |

## Contract

1. Work in a new study folder. Copy the export to `raw/` without editing it. Record its checksum, platform, export date, file type and whether it contains participant data.
2. Read [references/platform-exports.md](references/platform-exports.md). Inspect the actual file, because platform settings and export versions differ.
3. Run `scripts/map_columns.R --input FILE --platform PLATFORM --output bridge/crosswalk.csv`. The script proposes names only and never confirms meaning. Columns that share a LimeSurvey or Qualtrics question stem carry a note that they may form 1 multi-select or array question. The script exits 1 by design, because every row awaits the researcher's decision. Exit 2 means it could not run, so show the error and stop. `--help` lists the arguments.
4. Compare every source column with the final surveyframe instrument. Record the item ID, stored values, labels, missing codes, multi-select handling and any transformation. Write a proposed decision for each row, `APPROVE`, `CHANGE`, `DROP` or `HOLD`, with its reason in the `notes` column. Leave the `decision` column at `REVIEW`. Only the researcher changes `decision`.
5. Stop for researcher approval. Import no crosswalk that contains `REVIEW` or `HOLD`.
6. Use `scripts/apply_crosswalk.R RAW.csv APPROVED.csv STUDY.sframe NEW_OUTPUT_DIR` for approved CSV header mappings. For value recoding or restructuring, save a separate approved conversion script. Never change the raw export. Keep platform timestamps, response IDs, durations, consent and quality fields available for audit, including those that are not questionnaire items.
7. Read the prepared copy with `read_responses()`. Save `sframe_response_problems()`, missing columns, row counts and conversion decisions under `evidence/`.
8. Resolve only documented data problems. Rerun the conversion and response checks from the unchanged raw export.
9. Hand the validated response object and evidence directory to `surveyframe-analyse`.

## Evidence rule

Only the saved output counts as evidence. State no response count, missingness value, import result or mapping result unless it appears in a saved file under `evidence/`.

## Failure guide

A row marked Anticipated is a likely failure that no surveyframe record documents yet.

| Symptom | Cause | Fix | Source |
|---|---|---|---|
| Every response fails its allowed values | The export holds labels where the instrument expects stored codes, or the reverse | Use the approved choice-set map to convert explicitly and retain the original column | Anticipated |
| A Likert scale is read as text | Text labels were imported without ordered codes | Map exact labels to declared stored values, then check unmapped values | Anticipated |
| 1 question becomes several columns | The platform expands a multi-select or matrix question | Record the layout, map each sub-column to its item or option and define the combination rule | surveyframe 0.4.2 NEWS: a multi-select stored as 1 value failed a branch rule. `tests/cases/`: LimeSurvey sub-question columns |
| `99` appears as a real answer | A platform or prior workflow used a sentinel for missing data | Convert only documented sentinel values to missing and save a count of changes | surveyframe 0.4.3 NEWS: a scored `99` code dropped alpha from .78 to .04 |
| Item IDs appear in the wrong header row | A Qualtrics file contains multiple header rows | Identify the machine-name row and keep the label rows as metadata | Anticipated |
| Imported rows include previews or tests | Platform metadata was dropped before filtering | Retain status and response-type columns. Document exclusions before analysis | surveyframe 0.4.2 NEWS: test responses reached the response Sheet |

## Not for

- Calling platform APIs, changing live surveys or downloading data with credentials.
- Designing the instrument. Use `surveyframe-design`.
- Exporting validated responses for SPSS, Stata or another format. Use `surveyframe-analyse`.
- Analysing or reporting results. Use `surveyframe-analyse`, then `surveyframe-report`.

## Common mistakes

- Editing the only copy of an export.
- Accepting similar column names as proof of meaning.
- Dropping metadata before identifying previews, duplicates or incomplete submissions.
- Combining multi-select values with an undocumented delimiter.
- Using the repository's test fixtures, or any invented file, as a study's export.
- Uploading participant data to a chat or repository.

## Limits

- Export formats vary by platform version, language, question type and export settings.
- The repository keeps small format fixtures in `tests/fixtures/bridge/` for its own tests. The skill never offers them to a researcher.
- The script reads delimited text. Convert proprietary files locally with a suitable audited tool.
- The researcher must confirm the crosswalk and all exclusions.

## Optional read-only review

Ask Codex to compare the raw headers, approved crosswalk, conversion script and saved response checks. Tell it: "Review only. Do not edit files or participant data. Report findings with file and line references, and distinguish confirmed mapping errors from questions."
