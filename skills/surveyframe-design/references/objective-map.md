# Objective map

Complete this map before drafting questions. One row should support one decision. Add rows when the study has distinct decisions.

| Field | What to record |
|---|---|
| Study objective | The specific knowledge the study must produce |
| Population and setting | Who the inference concerns, where, and when |
| Decision | What someone will decide after seeing the result |
| Construct | The concept that must be measured |
| Operational definition | What counts as evidence of the construct in this study |
| Item source | Citation and item identifier, or `author-written` or `AI-assisted` |
| Response format | Stored values, displayed labels, order, and missing-value treatment |
| Planned analysis | An exact current surveyframe method identifier from [analysis-methods.md](analysis-methods.md) and the variables it needs |
| Decision rule | How the saved analysis output will inform the decision |

## Checks

1. Each item maps to a construct or necessary study operation such as consent or eligibility.
2. Each construct maps to the objective and planned analysis.
3. The response format supplies the measurement level and variation the analysis requires.
4. The decision rule is interpretable without inventing a threshold after seeing responses.
5. Demographic questions are included only when they serve a stated analysis, sampling, or reporting need.

## Worked author-written example

The wording below is an illustration, not a validated scale.

| Field | Example |
|---|---|
| Study objective | Describe students' satisfaction with a new library booking service |
| Population and setting | Students who used the service during the first teaching term |
| Decision | Decide whether to retain the present booking flow or investigate redesign |
| Construct | Satisfaction with the booking process |
| Operational definition | An evaluative response to completing a booking |
| Item source | `author-written` |
| Response format | 1 `Very dissatisfied` to 5 `Very satisfied`; non-response stored as missing |
| Planned analysis | Descriptive distribution of the item |
| Decision rule | Review the distribution with usability comments; no post hoc pass threshold |

The mapping structure is author-written for this skill. It reflects the design-first workflow documented by surveyframe and does not reproduce a proprietary instrument.
