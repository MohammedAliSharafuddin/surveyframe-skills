# Validation cases

5 contrasting cases check that the skills keep their promises on different kinds of study. Each case uses a bundled surveyframe demo or a synthetic export from this repository. None holds participant data.

Run them from the repository root:

```sh
Rscript tests/cases/run_cases.R --output cases-output
```

The script writes `cases.tsv` with 1 row per output field and exits 0 when no field is a FAIL.

| Case | Input | What it checks |
|---|---|---|
| 1 Likert scale study | demo `likert_scale` | The declared plan runs complete, the run summary records 55 rows and labels the data as a demo, every report number and sentence traces to evidence and an altered number stops the report. |
| 2 Mixed open and closed survey | demo `open_text` | The exit code reflects incomplete results and saved warnings, each incomplete result has a reason, text methods run and report numbers trace to evidence. |
| 3 Qualtrics export | `skills/surveyframe-bridge/examples/qualtrics_synthetic.csv` | The crosswalk waits for review, the 7 Qualtrics metadata columns are recognised, an approved crosswalk converts against an author-written instrument, rows and values survive a strict read and the raw export is unchanged. |
| 4 LimeSurvey export | `skills/surveyframe-bridge/examples/limesurvey_synthetic.csv` | The crosswalk waits for review, sub-question columns are noted as a possible multi-select and a value map or a HOLD decision stops the header-only conversion. |
| 5 Articles-to-questionnaire draft | demo `citing_sources` with `articles-register.tsv` | The draft validates, every item has a register row with its exact wording, cited keys exist in the instrument and no row claims a source, validation or adaptation that the record does not support. |

## Scoring

| Result | Meaning |
|---|---|
| PASS | The field is as the skill promises. |
| ISSUE | The output is safe, but a skill or script leaves the researcher to notice something. Improve the skill or script. |
| FAIL | The output is wrong, or a promised stop did not happen. |

## Fixtures

The instruments in cases 3 and 4 are author-written for these tests and are not published scales. `articles-register.tsv` records the demo's own item wording as "demo wording, origin not stated". The demo cites `mayer_1995` for the trust construct, so the register records that key against the construct and claims nothing about the item wording.

The articles-to-questionnaire conversation itself is a model task. Its live test with a realistic request is in the Codex test brief.
