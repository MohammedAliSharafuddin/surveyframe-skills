# Bridge test fixtures

**Never study data.** Every `*_synthetic.csv` file here is made up for this repository's tests.

These 6 files are test fixtures for `tests/smoke.R` and `tests/cases/run_cases.R`. They were written for this repository on 2026-12-07 to check column inspection and crosswalk creation. They hold made-up records only, and no participant supplied any value. They are not study data, and no skill offers them to a researcher.

An assistant must never copy, adapt or extend these files to stand in for a study's responses. When a study has no real responses yet, the work stops after the questionnaire and analysis plan.

| File | Format represented | Source | Licence |
|---|---|---|---|
| `qualtrics_synthetic.csv` | Qualtrics-like single-header CSV | Author-written format fixture | MIT, with this repository |
| `limesurvey_synthetic.csv` | LimeSurvey-like CSV | Author-written format fixture | MIT, with this repository |
| `redcap_synthetic.csv` | REDCap-like checkbox CSV | Author-written format fixture | MIT, with this repository |
| `google_forms_synthetic.csv` | Google Forms-like CSV | Author-written format fixture | MIT, with this repository |
| `surveymonkey_synthetic.csv` | SurveyMonkey-like CSV | Author-written format fixture | MIT, with this repository |
| `kobo_synthetic.csv` | Kobo-like CSV | Author-written format fixture | MIT, with this repository |

These fixtures are not copied from, endorsed by or guaranteed to match the current export of any named platform. The researcher must inspect a real export locally before converting participant data. The files moved here from `skills/surveyframe-bridge/examples/` on 2026-12-14, so the installed skills no longer ship them.
