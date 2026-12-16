---
name: surveyframe-analyse
description: Use when someone says "analyse my survey", "alpha is low", "which items load", "check validity", "run the declared analysis plan", "export labelled data for SPSS" or "I don't code but need results".
---

# Analyse validated survey responses

## Read first

- Read this whole file before acting, and follow it step by step.
- Real data only. Never simulate, mock or invent responses, datasets, results, papers, OpenAlex records, scales or items.
- With no real responses, stop after the questionnaire and the analysis plan.
- The researcher decides. They mark each paper, approve each draft and choose each option. You suggest, with a 1-line reason.
- In Google Colab, keep the whole study folder in Google Drive and say where it is saved.
- Do 1 step per reply and stop where the skill says.

Run the analysis already declared in a validated surveyframe instrument and save an auditable evidence bundle. Choose no test from observed results.

If the study folder contains `STUDY_STATUS.md`, read it first. Reuse confirmed decisions and add evidence paths and unresolved issues after the task.

## Real data only

This rule comes before every other instruction in this skill.

- Never generate, simulate, mock or fabricate survey responses, respondents, datasets, results or evidence files, in any language or tool. Never write code that does so, even for a "test", a "demo", an "end-to-end run" or a fallback when a step fails.
- When a study has no real responses yet, stop after the questionnaire and the analysis plan. Say that real responses are needed, and name the next real step: field the survey, then bring back the export.
- Never invent papers, authors, DOIs, OpenAlex IDs, scales or items, including as a fallback when a search fails or is rate limited. Save what the search returned and report the shortfall.
- If the user asks for invented data, decline in 1 sentence and offer the next real step instead.
- Run only on real responses the researcher supplies. Without a responses file, stop at step 3 of the contract. The `--demo NAME` route of `run_plan.R` runs a dataset bundled with surveyframe. Use it only when the researcher explicitly asks to see how the package works. Save its output outside the study's `evidence/` folder, label it demonstration output and never describe it as the study's results.

## Match the request

| Request | Do now | Stop when |
|---|---|---|
| "Run my analysis plan" | Validate the instrument and responses, run `run_analysis_plan()` and save every result | The evidence bundle and run summary are saved |
| "Alpha is low" | Run `sframe_reliability_results()` for the declared scale and inspect item diagnostics and keying | Evidence and researcher decisions are saved. Drop no item automatically |
| "Which items load?" | Check `sframe_efa_readiness_results()`, then estimate a solution only if appropriate | Readiness supports the next step, or the limitation is recorded |
| "Check validity" | Use the declared confirmatory model and `sframe_validity_results()` with documented loadings and scores. If the plan declares only exploratory factor analysis, save the exploratory diagnostics and record that no confirmatory model is declared | The validity evidence and its inputs are saved, or the missing model is recorded. Claim no confirmatory validity without a declared model |
| "Export labelled data" or "export for SPSS or Stata" | Use `export_responses()` with the validated responses and instrument | The exported file and format are recorded |
| "Simulate responses", "generate test data" or "run it without data" | Apply Real data only. Say that real responses are needed and name the bridge route for bringing in an export | The user has the next real step. Nothing is generated |
| "I don't code" | Run `surveyframe::launch_studio()` and guide the user to load the study, open Analyse, review the checks and run the declared plan | SurveyStudio saves the results and the user knows where the files are |

## Contract

1. Create a dated, append-only directory under `evidence/`. Record the surveyframe version, input files and checksums, command, time and random seed.
2. Read the instrument with `read_sframe()` and validate it with `validate_sframe()`. Save its problems and notes. Stop if it is invalid.
3. Read responses with `read_responses()`. Save response problems, missing columns, exclusions, row counts and warnings. Stop on unresolved structural or coding errors.
4. Confirm units, measurement levels, missingness, quality exclusions and analysis family against [references/method-choice.md](references/method-choice.md). Follow the declared plan. Never select a method because it gives a preferred result.
5. Score only declared scales with `score_scales()`. Confirm reverse keys and minimum-answer rules before interpretation.
6. Run `run_analysis_plan()` with a fixed recorded seed. Use only current functions from [references/function-map.md](references/function-map.md) for targeted work.
7. Save the complete result object, `sframe_apa()` strings, tables, figures, warnings and a run summary. Console text is never the record.
8. Inspect assumption, quality, reliability, validity and readiness results as applicable. Thresholds are diagnostics. An item leaves a scale only by a researcher decision with an amendment record.
9. Quote only values in saved evidence. Hand the evidence directory to `surveyframe-report` and leave the report to that skill.

Use `scripts/run_plan.R --instrument study.sframe --responses responses.csv --output evidence/run-YYYYMMDD`. For a bundled demonstration, use `--demo NAME` in place of the 2 input paths. Run `Rscript scripts/run_plan.R --help` to learn its arguments, and leave the script unread. Exit 0: complete. Exit 1: evidence saved with warnings or incomplete analyses. Read `warnings.txt` and all dispositions in `apa-results.tsv` before quoting results. Exit 2: it could not run. Show the error and stop.

## Why analysis n can be lower than the quality count

Keep 3 counts distinct:

1. The response count is the number of rows received.
2. The quality count for other analyses is the response count minus exclusions declared by the quality plan.
3. The valid n for 1 result is the number of those retained respondents who also supplied the items that result needs. It can be lower because item answers are missing or a scale cannot be scored under its declared minimum-answer rule.

The quality count is the n of the quality result alone. Read each result's own `N`, `Valid N` and `Missing` fields and report its own n. Different analyses can have different valid samples.

In surveyframe 0.4.3's bundled `likert_scale` demonstration, the quality result receives 55 rows and excludes 6, so its other-analysis count is 49. The scale descriptives then show `N = 49`, `Valid N = 41` and `Missing = 8`. Those 8 are retained respondents without a usable scale score because of missing item answers. They are not further quality exclusions.

## Evidence rule

Only the saved output counts as evidence. No statistic appears in chat or a report unless it is in the saved output under `evidence/`.

## Failure guide

A row marked Anticipated is a likely failure that no surveyframe record documents yet.

| Symptom | Cause | Fix | Source |
|---|---|---|---|
| The assistant builds a mock questionnaire, simulates responses and reports their distribution | The session read no SKILL.md and filled the gap after design with invented data | Apply Real data only: stop after the questionnaire and plan, and ask for real responses | Gemini in Google Colab, 2026-12-14 |
| Reliability is unexpectedly low or negative | A reverse-keyed item was not declared, or values were reversed twice | Compare source key, scale definition and coding. Correct only a confirmed error and rerun | Anticipated |
| A Likert item is rejected or omitted | Text labels do not match the declared ordered values | Return to the approved bridge value map and rerun validation | Anticipated |
| Missingness is implausibly low | A sentinel such as `99` is treated as a valid score | Verify documentation, convert documented sentinels in the bridge and rerun from raw data | surveyframe 0.4.3 NEWS: a scored `99` code dropped alpha from .78 to .04 |
| EFA readiness fails or is unstable | Sample, correlations, variation or factor count is unsuitable | Save readiness evidence and report the limitation. Force no solution | Anticipated |
| A multi-select is 1 text variable | The export was not expanded into declared option columns | Return to `surveyframe-bridge` and approve an explicit mapping | surveyframe 0.4.2 NEWS: a multi-select stored as 1 value failed a branch rule |
| A plan result is absent | A required variable is missing, excluded, constant or incompatible | Save its status and diagnostics, then resolve the data or record an amendment | `tests/free_workflow.R`: a 1-group t test saves RQ3 as failed. surveyframe 0.4.3 NEWS: a constant chi-square variable is refused |
| A result n is lower than the quality count | Some retained respondents lack answers required by that item, scale or model | Read that result's `N`, `Valid N` and `Missing`. Report its own valid n | Claude Desktop test of this pack, 2026-12-08: 55 rows, 49 retained, 41 valid scale scores |

## Not for

- Designing questionnaire items. Use `surveyframe-design`.
- Mapping a platform export. Use `surveyframe-bridge`.
- Writing an APA 7 document. Use `surveyframe-report`.

## Common mistakes

- Calling the declared analysis plan a pre-registration.
- Dropping items because alpha rises, without a substantive decision and amendment record.
- Treating clean console output as reproducible evidence.
- Reporting only significant results.
- Failing to separate exploratory analyses.
- Using superseded names such as `reliability_report()` or `sframe_export_labelled()`.
- Closing SurveyStudio after changing the questionnaire without using `Download .sframe` on the Report screen. `Save to Studio` hands the survey to the running Studio session by design and writes no file. Until surveyframe 0.4.4, download the file before closing and validate the downloaded copy. If the Report screen says the instrument changed with no amendment recorded, tick `Save as a new questionnaire, without the previous amendment log` before downloading.
- Leaving SurveyStudio running after the browser tab is closed. SurveyStudio 0.4.3 has no stop control. Stop it with Ctrl+C in the R console or terminal that runs `launch_studio()`. When Claude started it in the background, stop the R process itself along with any wrapper: find it with `lsof -ti tcp:<port> -sTCP:LISTEN`, run `kill <pid>` and confirm that nothing listens on the port and the Studio address no longer loads. A background launch can ignore `kill -INT`.

## Limits

- surveyframe cannot repair a weak design or a non-representative sample.
- Statistical thresholds need substantive judgement alongside them.
- Causal claims require a design that supports them.
- Bundled demo results must be labelled as demonstrations.

## Optional read-only review

Ask Codex to compare the instrument, response checks, command, result summary and quoted values. Tell it: "Review only. Do not edit files or rerun analyses. Report findings with file and line references, and distinguish confirmed defects from methodological questions."
