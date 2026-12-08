# Browser starter validation

Tested with surveyframe 0.4.3.

| Check | Result |
|---|---|
| Synthetic export | Parsed in R and in a fresh Codex CLI simulation. Two rows, four columns, no missing cells and no duplicate rows. The quoted comma remained in one field. |
| Incomplete instrument source | Fresh Codex CLI simulation reported `Source incomplete`, retained the candidate wording and requested the source instrument and scoring rules. |
| Analysis and reporting | The `likert_scale` demo saved five analysis results. Direct Markdown and Quarto HTML rendering each passed the check for 15 unique numeric tokens and five saved APA sentences. |
| Optional OSF preparation | The `first_survey` demo generated 29 OSF answers and wrote a Markdown file locally. No registration was submitted. |

The browser examples were simulated in Codex CLI. Compatibility with individual
ChatGPT, Claude and Qwen web sessions is open for testing.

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
