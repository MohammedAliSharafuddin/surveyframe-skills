# Item-source register

Every substantive item must have a source record before it enters the instrument.

| Field | Required entry |
|---|---|
| Item ID | Stable surveyframe item ID |
| Wording | Exact wording presented to respondents |
| Source status | Full citation, public-domain source, or `author-written` or `AI-assisted` |
| Source item | Page, table, appendix, or item number |
| Changes | Every wording, response-option, timeframe, translation, or mode change |
| Permission | Licence, permission, public-domain basis, or `permission to confirm` |
| Construct | Construct named in the objective map |
| Keying | Direction and any reverse scoring, checked against the source |
| Researcher approval | Name or initials and date |

## Rules

1. Copy only wording the user supplied or wording available from a source the user can lawfully use.
2. Mark new wording `author-written` or `AI-assisted` as applicable. Do not describe it as validated, standard, or adapted from a scale unless the record supports that statement.
3. Put quotations around exact source wording. Describe all modifications separately.
4. Do not infer missing items in a multi-item scale. Ask for the complete source.
5. Keep the citation with the instrument through `sframe_reference()` and `sframe_add_references()` where the source is suitable for inclusion.
6. If reuse terms are uncertain, keep a placeholder and stop before distribution.

## Public guidance used for item review

- American Association for Public Opinion Research. *Best Practices for Survey Research*. https://aapor.org/standards-and-ethics/best-practices/
- Pew Research Center. *Writing Survey Questions*. https://www.pewresearch.org/writing-survey-questions/
- UK Government Analysis Function. *Questionnaire design guidance*. https://analysisfunction.civilservice.gov.uk/policy-store/questionnaire-design-guidance/

These sources guide the review process. They are not sources for scale items in a user's questionnaire.
