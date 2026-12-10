# Method check

Author-written guidance. It helps a student see whether a survey can answer each research question. The student and supervisor decide.

## Check each research question

| The question asks | A survey fits when | Consider instead |
|---|---|---|
| How many, how much or how often | The population can be reached and asked the same questions | Records or existing data, if they already hold the answer |
| Whether groups differ | The groups can be identified in the answers | An experiment, if the student wants to show that 1 thing causes another |
| Whether 2 things go together | Both can be measured with questions | Existing data, if a public dataset measures both |
| How or why people experience something | The reasons can be listed in advance as answer options | Interviews or focus groups, when the reasons are not yet known |
| What people actually do, in detail | Self-report is good enough for the decision | Observation or logs, when self-report is likely to be inaccurate |

## Practical checks

Ask about each and record the answer:

1. Can the student reach the population, and how? Sampling options come from `sframe_sampling_methods()` when R runs: probability, non-probability and census methods.
2. Is the expected number of answers enough for the planned analysis? The design stage estimates this with `sframe_sample_size_plan()`. Here, only note whether a few dozen or a few hundred answers are realistic.
3. Are any questions sensitive, and does the population include minors or vulnerable people? If so, flag ethics early.
4. Does a published scale exist for each construct? This is checked in the scoping search.

## Saved record

`start/method-check.md` holds 1 row per research question:

| Research question | Kind | Survey fits | Reason | Alternative considered | Student decision | Supervisor checkpoint |
|---|---|---|---|---|---|---|

If the student keeps a survey where the table suggests another method, record their reason and leave the supervisor checkpoint pending.

## Further reading

Point the student to their department's research methods reading list. Name a methods textbook only when the student supplies it or it is in the saved search log.
