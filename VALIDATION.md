# Validation

Run on 2026-12-07 from the repository root. Every R command ran serially in its own user scope with `MemoryMax=2500M`. The temporary output directory was outside the repository and contained synthetic or bundled demonstration data only.

Environment: R 4.6.0, surveyframe 0.4.3, Quarto 1.8.24, lavaan 0.7.3, psych 2.6.9 and haven 2.5.5.

## Commands and results

The validation used `RUN_DIR=$(mktemp -d /tmp/surveyframe-validation-XXXXXX)`.

The 6 export files named below moved from `skills/surveyframe-bridge/examples/` to `tests/fixtures/bridge/` on 2026-12-14. The commands are kept as they ran.

| Command | Result |
|---|---|
| `systemd-run --user --scope -p MemoryMax=2500M Rscript scripts/doctor.R --check` | PASS. All 6 checks were OK and the script reported ready. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript scripts/build_function_map.R` | PASS. Wrote 137 of the 139 current functions in 17 groups and 81 superseded names for surveyframe 0.4.3. The 2 left out are exported helpers on an internal help page. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-bridge/scripts/map_columns.R --input skills/surveyframe-bridge/examples/qualtrics_synthetic.csv --platform qualtrics --output "$RUN_DIR/qualtrics-crosswalk.csv"` | PASS. Wrote 10 rows, all marked `REVIEW`. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-bridge/scripts/map_columns.R --input skills/surveyframe-bridge/examples/limesurvey_synthetic.csv --platform limesurvey --output "$RUN_DIR/limesurvey-crosswalk.csv"` | PASS. Wrote 8 rows, all marked `REVIEW`. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-bridge/scripts/map_columns.R --input skills/surveyframe-bridge/examples/redcap_synthetic.csv --platform redcap --output "$RUN_DIR/redcap-crosswalk.csv"` | PASS. Wrote 6 rows, all marked `REVIEW`. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-bridge/scripts/map_columns.R --input skills/surveyframe-bridge/examples/google_forms_synthetic.csv --platform google-forms --output "$RUN_DIR/google-forms-crosswalk.csv"` | PASS. Wrote 4 rows, all marked `REVIEW`. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-bridge/scripts/map_columns.R --input skills/surveyframe-bridge/examples/surveymonkey_synthetic.csv --platform surveymonkey --output "$RUN_DIR/surveymonkey-crosswalk.csv"` | PASS. Wrote 8 rows, all marked `REVIEW`. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-bridge/scripts/map_columns.R --input skills/surveyframe-bridge/examples/kobo_synthetic.csv --platform kobo --output "$RUN_DIR/kobo-crosswalk.csv"` | PASS. Wrote 7 rows, all marked `REVIEW`. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-analyse/scripts/run_plan.R --demo likert_scale --output "$RUN_DIR/evidence"` | PASS. Saved 5 analysis results, APA text, a run summary and warnings output. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-report/scripts/render.R --evidence "$RUN_DIR/evidence" --output "$RUN_DIR/report" --format html` | PASS. Quarto rendered `report.html` and saved its source, logs and render summary. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-report/scripts/check_numbers.R --draft "$RUN_DIR/report/report.qmd" --evidence "$RUN_DIR/evidence" --output "$RUN_DIR/report/number-check.tsv"` | PASS. Checked 15 unique numbers and found 0 unsupported numbers. |

## Summary

PASS: 11 commands. ISSUE: 0. FAIL: 0.

Every repository R script was executed. The bridge script was exercised on all 6 supplied platform examples. The analysis and reporting chain completed from bundled demonstration data to a rendered HTML report, and every number in the Quarto source appeared in the saved evidence.

This validation establishes that the scripts ran on this machine with the stated examples. It does not establish that a real platform export will have the same layout, that a statistical claim has the correct substantive meaning or that a rendered report satisfies a target journal without human inspection.

## Repair validation, report wording

Run on 2026-12-07 after the Claude Desktop row 6 finding.

| Command | Result |
|---|---|
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-analyse/scripts/run_plan.R --demo likert_scale --output "$RUN_DIR/evidence"` | PASS. The TSV used doubled embedded quotes, and reading it returned the exact 5 `sframe_apa()` sentences. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-report/scripts/render.R --evidence "$RUN_DIR/evidence" --output "$RUN_DIR/report" --format html` | PASS. `report.qmd` preserved `For "Perceived organisation",` and Quarto rendered the report. |
| `systemd-run --user --scope -p MemoryMax=2500M Rscript skills/surveyframe-report/scripts/check_numbers.R --draft "$RUN_DIR/report/report.qmd" --evidence "$RUN_DIR/evidence" --output "$RUN_DIR/report/number-check.tsv"` | PASS. Checked 15 unique numbers and all 5 saved APA sentences, with 0 failures. |
| The same wording check against a copy with the RQ1 construct wording changed | PASS as a negative control. The checker exited 1 and marked RQ1 wording `FAIL`. |

## Repair validation, SurveyStudio design route

Run on 2026-12-07 after the Claude Desktop row 7 finding.

| Command | Result |
|---|---|
| `systemd-run --user --scope -p MemoryMax=2500M Rscript -e 'surveyframe::launch_studio(screen="design", port=39393, host="127.0.0.1", launch.browser=FALSE)'` | PASS. The live 0.4.3 app opened on Design. Its sidebar contains separate Design and Plan entries, the Design header contains `Save to Studio` and there is no Review screen. The live page did not display a saved file location. |

## Repair validation, analysis method names

Run on 2026-12-07 after the Claude Desktop row 3 note.

| Command | Result |
|---|---|
| `systemd-run --user --scope -p MemoryMax=2500M Rscript -e 'ids <- surveyframe:::sframe_dispatch_methods(); x <- readLines("skills/surveyframe-design/references/analysis-methods.md"); rows <- grep("^\\| `", x, value=TRUE); doc <- gsub("`", "", unlist(regmatches(rows, gregexpr("`[^`]+`", rows)))); stopifnot(length(ids) == 59L, identical(ids, doc), "frequency" %in% doc, !"frequencies" %in% doc)'` | PASS. The 59 identifiers in `analysis-methods.md` exactly matched the installed surveyframe 0.4.3 dispatch registry; `frequency` was present and `frequencies` was absent. |

## Repair validation, analysis sample counts

Run on 2026-12-07 after the request to explain differing counts.

| Command | Result |
|---|---|
| `systemd-run --user --scope -p MemoryMax=2500M Rscript -e 'd <- surveyframe::sframe_demo("likert_scale", preview=FALSE); r <- surveyframe::run_analysis_plan(d$responses, d$instrument, plots=FALSE, seed=20260828L, strict=FALSE, exclusions=TRUE); stopifnot(r$RQ5$summary$n_respondents == 55L, r$RQ5$summary$n_excluded == 6L, r$RQ5$summary$n_respondents - r$RQ5$summary$n_excluded == 49L, r$RQ1$table$N == 49L, r$RQ1$table$`Valid N` == 41L, r$RQ1$table$Missing == 8L)'` | PASS. Quality exclusions reduced 55 rows to 49. Missing scale-item answers reduced the descriptive result's valid n to 41, with 8 missing scale scores. |

Repair validation summary: the affected report, Studio, method-name and sample-count checks all passed under the 2500 MB cap. Claude Desktop rows 1, 6 and 7 still need fresh hands-on retests because local validation does not replace the Desktop result table.

## Script conventions from openai/mcpfs

Run on 2026-12-08 after adding `--help`, the exit-code rule (0 done, 1 needs the researcher's decision, 2 could not run) and `skills/MANIFEST.tsv`. Each command ran serially under `systemd-run --user --scope -p MemoryMax=2500M`.

| Command | Exit | Result |
|---|---|---|
| `Rscript <script> --help`, for each of the 7 scripts | 0 | PASS. Each printed its header: purpose, usage, files written and exit codes. |
| `Rscript scripts/doctor.R --check` | 0 | PASS. Ready. |
| `Rscript scripts/build_function_map.R` | 0 | PASS. 137 of 139 current functions, 17 groups, 81 superseded names. |
| `Rscript scripts/build_manifest.R`, then `--check` | 0, 0 | PASS. 23 skill files written and matched. |
| `map_columns.R` on each of the 6 synthetic exports | 1 | PASS. Every crosswalk written with all rows `REVIEW`. 1 is the designed result. |
| `map_columns.R --platform nope` | 2 | PASS. Unknown platform refused. |
| `run_plan.R --demo likert_scale` | 0 | PASS. 5 results saved, no warnings. |
| `run_plan.R` with no arguments | 2 | PASS. Refused with "Required: --output DIRECTORY". |
| `render.R --format html` | 0 | PASS. Quarto rendered the report. |
| `check_numbers.R` on the rendered source | 0 | PASS. 15 numbers and 5 saved sentences, 0 failures. |
| `check_numbers.R` on a copy with the RQ1 construct name changed | 1 | PASS as a negative control. 4 failures. |
| `build_manifest.R --check` after appending a space to one reference file | 1 | PASS as a negative control. 1 of 23 files differs. `doctor.R --check` reported it as a note and still exited 0. |
| `build_manifest.R --check` after restoring the file | 0 | PASS. |

PASS: 27 runs. ISSUE: 0. FAIL: 0.

## Codex CLI retest of design row 8

Run on 2026-12-08 in fresh Codex CLI 0.174.0 sessions with surveyframe 0.4.3 and separate temporary study folders. This supplements the Claude Desktop result.

| Check | Observation |
|---|---|
| Intake and partial reply | Codex offered SurveyStudio, asked five defaulted questions and ended with the required prompt. It kept the intake pending when the tester changed only eligibility and created no study files. |
| SurveyStudio route | The baseline session could not connect its browser to Studio. It used R after the tester had approved Studio, then disclosed the switch after saving. The revised intake offers Studio and asks the tester to approve the executable route up front. |
| Scoring scale | The baseline R file passed 32 structural checks but contained zero declared scales. The skill and checklist now require a named scoring scale in the saved instrument and a check of its definition. |
| Numbered revision | In the baseline R session, replying only `1` made overall satisfaction required. A read-back comparison found no other design changes. Surveyframe revalidated the file. The reply added a summary and evidence after the path, so the skill now requires exactly two final lines. |
| Revised intake and first draft | Codex offered user-operated SurveyStudio and stated why R was recommended before asking for approval. On `ok`, it saved six items, a three-item mean scale and six analysis-plan entries. All 32 structural checks passed. Four artificial response rows scored 4, missing, 1 and 3 as expected, including a row where the unscored `99` response left fewer than two valid answers. |
| Revised `ok` turn | The saved final instrument matched the first draft on items, choices, scales, branching and analysis plan. The resumed session used the earlier closeout wording, with a summary and the label and path on one line. |
| Final reply replay | A fresh Codex context read the current skill and replayed the final `ok` against a copy of the saved draft. The reply contained only `Final draft saved` and the existing file path on separate lines. The saved final passed all 32 checks with zero problems and matched the draft byte for byte. |

The numbered revision, unchanged `ok` path and final response format were verified in Codex. The SurveyStudio browser path was blocked in the CLI session. The Claude Desktop row 8 retest remains open.

## Free browser starter build

Both synthetic examples in `BROWSER_START.md` passed in a fresh, read-only Codex CLI simulation. The export had 2 rows, 4 columns, no missing cells and no exact duplicate rows. The incomplete scale example stayed `Source incomplete` and no substitute items were generated. Surveyframe 0.4.3 generated 29 OSF answers locally, without submitting a registration. The Likert demo produced 5 results, and the direct Markdown and Quarto HTML report sources each passed 20 checks. Quarto HTML succeeded with writable XDG cache and configuration directories. Signed-in tests on the free browser versions of ChatGPT and Qwen remain open.

## OpenAlex candidate search

A live keyless search for university library study room booking student satisfaction saved 50 distinct unreviewed candidates. OpenAlex reported HTTPS PDF links and CC licences for 35 selected locations. These records were not screened for relevance and no PDFs were downloaded or verified. A blank query and an existing output directory both returned exit 2.

## Synthetic free workflow acceptance

`Rscript --vanilla tests/free_workflow.R` passed with Surveyframe 0.4.3
on the release snapshot. The fixture staged an approved synthetic PDF and
rejected a non-PDF, preserved the frozen instrument and raw CSV, rejected
an unresolved mapping, applied an approved header mapping and verified a
separate pilot CSV. It generated the optional OSF answers, codebook and
native notebook bundle. Two independent Markdown report builds matched.

In the single-group case, the analysis runner exited 1, the report printed
RQ3's failure reason and the report checker exited 1. No participant file
or external service was used. The notebook was generated, and the report
rebuild check used Markdown. Real Google deployment, signed-in LLM web
tests and full specialist method coverage remain open.

## Verification and completion, 2026-12-10

Run on 2026-12-10 at commit `29bea92` with R 4.6.0, surveyframe 0.4.3 and Quarto 1.8.24. Every command ran serially under `systemd-run --user --scope -p MemoryMax=2500M`.

| Command | Exit | Result |
|---|---|---|
| `Rscript scripts/doctor.R --check` | 0 | PASS |
| `Rscript tests/smoke.R --html` | 0 | PASS. 39 runs, 39 PASS: every script with `--help`, the manifest and name checks, `map_columns.R` on the 6 synthetic exports, the analysis and report chain on 3 demos, Quarto HTML and 7 negative controls. |
| `Rscript tests/cases/run_cases.R` | 0 | PASS. 5 cases, 27 fields, 27 PASS. |
| `Rscript --vanilla tests/free_workflow.R` | 0 | PASS |
| `Rscript tests/check_names.R` | 0 | PASS. Every non-current name is listed on purpose in `tests/names-allowlist.tsv`. |

Other checks in the same work:

- A clean snapshot passed `claude plugin validate` and installed all 4 skills in an isolated configuration. `npx skills add` copied the 4 skill folders to `.agents/skills/` without `scripts/doctor.R`.
- `doctor.R --check` noted a changed skill file and still exited 0.
- A live SurveyStudio 0.4.3 walk of the design route passed steps 1 to 5, 8 and 9. Steps 4, 6 and 7 led to fixes in the design skill.
- The public-source step of `.github/workflows/check.yml` passed a clean release snapshot and failed both negative controls. The workflow has not yet run on GitHub.

These checks show that the scripts and skills behave as documented on this machine. Real platform exports, Claude Desktop rows 7 and 8, browser chat and Cowork remain open.

## Real-data rule and R 4.3 run, 2026-12-14

Run in a cloud Linux container with R 4.3.3 (Ubuntu 24.04 build), surveyframe 0.4.3 built from its GitHub source, Quarto 1.8.25, lavaan 0.6.17, psych 2.4.1 and haven 2.5.4. CRAN and Posit Package Manager were not reachable, so packages came from the Ubuntu archive and the github.com/cran source mirror.

Two Google Colab sessions with Gemini were reviewed before the change. In both, the assistant cloned this repository, ran the maintainer build scripts and never opened a `SKILL.md`. In the first, it hand-built a mock instrument, wrote its own HTML in place of `export_survey()`, generated 50 mock responses and reported their distribution as a successful end-to-end run. In the second, a rate-limited OpenAlex search was replaced by 50 invented records with made-up OpenAlex IDs, labelled a "High-Fidelity Fallback".

The second session also shows why its literature looked inaccurate. OpenAlex was reachable from Colab, and later requests returned real records. The assistant never ran `scripts/search_openalex.R`. It wrote its own Python search loop, sorted the results by citation count, used a made-up contact email address and kept paging to reach 50 records. Its airport service quality search returned "Language Models are Few-Shot Learners", "GPT-4 Technical Report" and air pollution papers at the top, and a later version returned crowdfunding and private equity papers. Its rapid paging also drew repeated rate limits (HTTP 429). The start skill now offers a search first when a study begins from a general question, registers papers the researcher brings, keeps OpenAlex relevance order, asks for an on-topic count and says "I could not search OpenAlex from this chat" when no search can run. The live OpenAlex API was not reachable from the test container, so the search script was checked with `--dry-run` only.

A later first-time-user run in Colab with Gemini found the skills and ran `search_openalex.R --all-access`, which saved 50 of about 1,400 matches. Gemini then kept 2 records by matching title words in code, offered to draft items from a paper nobody had read, read only the first 30 lines of the start skill, never opened `GEMINI.md`, never asked for authors or ORCID iDs and left the study on Colab's temporary disk. Every `SKILL.md`, `AGENTS.md` and `GEMINI.md` now opens with the same 6 "Read first" rules. The start skill asks 4 questions, including authors, the student marks each paper from a suggested mark and reason, and `new_study.R` refuses a Colab study folder outside Google Drive.

| Command | Exit | Result |
|---|---|---|
| `Rscript tests/check_rules.R` | 0 | PASS. 32 checks, including the Read first rules in the first 30 lines of every `SKILL.md`, `AGENTS.md` and `GEMINI.md`, and the authors question. Earlier checks: each of the 6 `SKILL.md` files carries the Real data only section and its 4 shared rules, `GEMINI.md` matches `AGENTS.md`, the README opens with the rule, the status templates match, `skills/` ships no data files, and the start and browser skills route a general question to an OpenAlex offer and a set of papers to a register. |
| `Rscript tests/smoke.R --html` | 0 | PASS. 51 runs, 51 PASS, including `search_openalex.R --dry-run`, an unknown option and `new_study.R` refusing a Colab folder outside Drive. Before the hashing fallback, the manifest and browser skill checks exited 2 on R 4.3.3. |
| `Rscript --vanilla tests/free_workflow.R` | 0 | PASS. Before the hashing fallback, it stopped at the manifest check on R 4.3.3. |
| `Rscript tests/cases/run_cases.R` | 0 | PASS. 27 fields, 27 PASS. |
| `Rscript tests/check_names.R` | 0 | PASS. 303 name uses, 214 current, 89 allowed by the allowlist. |
| `Rscript scripts/doctor.R --check` | 0 | Ready. The manifest line now appears on R older than 4.5.0. |
| `Rscript scripts/build_browser_skill.R --check` | 0 | The rebuilt zip matches its 11 sources. The zip on `main` also matched its sources before the change. |
| `claude plugin validate .` | 0 | Plugin and marketplace manifests pass. 1 directory warning: no plugin icon. |

