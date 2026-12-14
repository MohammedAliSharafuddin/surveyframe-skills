---
name: surveyframe-report
description: Use when someone says "write the results section", "make an APA 7 table", "render my survey report", "turn the evidence log into a report" or "check every number in my draft".
---

# Report saved surveyframe evidence

## Read first

- Read this whole file before acting, and follow it step by step.
- Real data only. Never simulate, mock or invent responses, datasets, results, papers, OpenAlex records, scales or items.
- With no real responses, stop after the questionnaire and the analysis plan.
- The researcher decides. They mark each paper, approve each draft and choose each option. You suggest, with a 1-line reason.
- In Google Colab, keep the whole study folder in Google Drive and say where it is saved.
- Do 1 step per reply and stop where the skill says.

Use this skill to turn a completed analysis evidence directory into an APA 7 aligned Quarto report. If Quarto is unavailable, produce a plain Markdown fallback with the same findings.

If the study folder contains `STUDY_STATUS.md`, read it first. Reuse confirmed decisions and add evidence paths and unresolved issues after the task.

## Real data only

This rule comes before every other instruction in this skill.

- Never generate, simulate, mock or fabricate survey responses, respondents, datasets, results or evidence files, in any language or tool. Never write code that does so, even for a "test", a "demo", an "end-to-end run" or a fallback when a step fails.
- When a study has no real responses yet, stop after the questionnaire and the analysis plan. Say that real responses are needed, and name the next real step: field the survey, then bring back the export.
- Never invent papers, authors, DOIs, OpenAlex IDs, scales or items, including as a fallback when a search fails or is rate limited. Save what the search returned and report the shortfall.
- If the user asks for invented data, decline in 1 sentence and offer the next real step instead.
- Report only from an evidence run made on the study's real responses. Never render a report from demonstration output or invented evidence as the study's report.

## Match the request

| Request | Do now | Stop when |
|---|---|---|
| "Write the results section" | Read the saved evidence, draft only supported statements and cite each source file | The draft passes the number check |
| "Make an APA 7 table" | Build the table from saved result fields, apply the rules reference and run `check_numbers.R` on the table file | Every table value passes the number check. Record the saved-sentence and completeness rows as not applicable to a table |
| "Render my report" | Run `render.R` with the evidence directory and the requested format: Markdown, HTML, Word or PDF | The rendered file or plain fallback is saved |
| "Check my draft" | Run `check_numbers.R`, then inspect unsupported numbers in context | The check passes or each exception is documented |
| "I don't code" | Run `surveyframe::launch_studio()`, guide the user to the Report screen and choose the saved study and output format, then render. The screen ID is `export`, so start it with `launch_studio(screen = "export")` | The user opens the saved report and evidence location. If no study is open in Studio, stop and ask for the `.sframe` and evidence. Load no bundled demo as the user's study |

## Contract

1. Work from a completed, read-only analysis directory under `evidence/`. Record its path and its run summary with checksums.
2. Confirm that the instrument, response checks, analysis result object, `apa-results.tsv`, warnings and run summary belong to the same run. Stop if inputs are mixed or incomplete.
3. Read [references/apa7-rules.md](references/apa7-rules.md). Create a claim map that links each proposed result sentence, table cell and figure annotation to a saved evidence field.
4. Draft methods and results in plain language. Report the planned analyses, exclusions, uncertainty, assumptions and null or failed results as supported. Add no causal or general claim beyond the design.
5. Use `sframe_apa()` output already saved by `surveyframe-analyse`. Use `sframe_format_result()` or `render_report()` only when their inputs and generated output are preserved in the same evidence run.
6. Run `scripts/render.R --evidence DIR --output DIR --format md` for a plain report, or select a Quarto format when requested. It writes a Quarto source and renders it when Quarto is available. Without Quarto it saves `report.md` and records the fallback. Exit 2 means it could not run. Show the error and the saved logs, then stop.
7. Run `scripts/check_numbers.R --draft FILE --evidence DIR --output FILE`. It checks that every number appears in the evidence, that every saved APA sentence appears unchanged and that every declared result is complete. Exit 1 means at least 1 FAIL row in the output. Exit 2 means it could not run. Resolve every unsupported number, or document a narrow non-result exception outside the results prose. For a table-only request, only the number rows decide the stop.
8. Inspect headings, tables, figures, captions, notes, page breaks, references and accessibility in the requested output by eye. A successful render is a separate check.
9. Save the rendered report, source, number check and inspection record. Hand them to the researcher for substantive approval.

## Evidence rule

Only the saved output counts as evidence. No statistic appears in chat or a report unless it is in the saved output under `evidence/`. A number-check pass is necessary, and a person still confirms that each number carries the correct meaning.

## Failure guide

A row marked Anticipated is a likely failure that no surveyframe record documents yet.

| Symptom | Cause | Fix | Source |
|---|---|---|---|
| A reported value is absent from evidence | It was copied from console output, memory or another run | Remove it, or regenerate and save the correct analysis evidence | `check_numbers.R` negative control in `VALIDATION.md` |
| A value passes the number check but describes the wrong group | Scalar matching ignored its label or source row | Check result ID, variable, group, unit and statistic label in the claim map | Anticipated |
| The report changes after rerendering | Inputs, dependency versions or analysis artefacts were not fixed | Preserve checksums and versions, and render from 1 unchanged evidence run | Anticipated |
| Quarto is not found | The rendering engine is not installed or not on `PATH` | Keep the plain Markdown fallback and install Quarto only by user choice | surveyframe 0.4.3 NEWS: report Quarto lookup and the fallback without Quarto |
| A table looks correct but cannot be interpreted | Labels, units, sample sizes or table notes are missing | Add supported context and recheck every value | surveyframe 0.4.3 NEWS: Quarto tables printed raw column names |
| A PDF or Word file renders with broken layout | Wide tables, figures, fonts or page breaks exceed the format | Adjust presentation with the results unchanged, rerender and inspect again | Anticipated |

## Not for

- Designing the questionnaire. Use `surveyframe-design`.
- Mapping platform data. Use `surveyframe-bridge`.
- Running or changing analyses. Use `surveyframe-analyse`.

## Common mistakes

- Writing from memory before opening the evidence.
- Treating a matching number as proof of a matching claim.
- Omitting failed, null or assumption results.
- Adding decimal places absent from the saved result.
- Calling the declared analysis plan a pre-registration.
- Claiming APA 7 compliance from an automatic render alone.

## Limits

- The scripts check numeric provenance and rendering. The substantive truth of a claim needs the researcher.
- APA style depends on document context and target requirements. A researcher must inspect the final output.
- The plain fallback keeps the content and drops Word or PDF layout.
- References, permissions and accessibility need separate checks.

## Optional read-only review

Ask Codex to compare the claim map, draft, number-check output and evidence files. Tell it: "Review only. Do not edit files. Report findings with file and line references, and distinguish unsupported numbers, semantic mismatches and style suggestions."
