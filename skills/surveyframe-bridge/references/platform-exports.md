# Platform export notes

These are inspection prompts, not fixed schemas. Check the platform documentation and the actual export settings used for each study.

| Platform | Common structure to inspect | Frequent risk |
|---|---|---|
| Qualtrics | CSV exports can include several header rows for variable names, question text and import IDs. Metadata precedes question columns | Reading the wrong header row, or mixing labels with recode values |
| LimeSurvey | Responses commonly include administration columns, question codes, subquestion suffixes and language-dependent labels | Treating question-code suffixes as unrelated items, or retaining incomplete test rows |
| REDCap | CSV headers normally use variable names. Checkbox fields expand to `field___code`. Event and repeat columns appear in longitudinal exports | Reading each checkbox as a separate construct, or losing event and repeat identity |
| Google Forms | A sheet or CSV commonly starts with `Timestamp`. Columns use displayed question text unless changed later in the sheet | Wording edits create unstable identifiers. Checkbox answers may be delimiter-joined |
| SurveyMonkey | Export layout depends on condensed or expanded choice settings. Metadata and question text can span header rows | Matrix and multi-select answers shift between compact and expanded layouts |
| Kobo | CSV and XLS exports include system fields beginning with `_`. Groups can affect column names. Select-multiple answers may be joined | Dropping audit fields too early, or confusing stored XML values with displayed labels |

## Inspection sequence

1. Save the unmodified export and a checksum.
2. Identify its encoding, delimiter, header rows and duplicate column names.
3. Identify machine IDs, displayed labels, stored values and language.
4. Identify metadata, consent, test, preview, incomplete, duplicate and deleted records.
5. Expand the instrument beside the export and map by meaning, not name similarity.
6. List every observed value before converting labels, missing codes, dates or multi-selects.
7. Save the approved crosswalk and a reproducible conversion script.

## Platform documentation

- Qualtrics: https://www.qualtrics.com/support/survey-platform/data-and-analysis-module/data/download-data/export-data-overview/
- LimeSurvey: https://www.limesurvey.org/manual/Export_responses
- REDCap: https://projectredcap.org/resources/
- Google Forms: https://support.google.com/docs/topic/9055404
- SurveyMonkey: https://help.surveymonkey.com/en/surveymonkey/analyze/exporting-survey-results/
- KoboToolbox: https://support.kobotoolbox.org/export_download.html

Links identify the relevant official documentation. Platform behaviour can change, so verify it for the export in hand.
