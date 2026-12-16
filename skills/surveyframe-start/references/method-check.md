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
2. Is the expected number of answers enough for the planned analysis? Follow [Population and sample size](#population-and-sample-size). The design stage estimates the planned n with `sframe_sample_size_plan()` once the analysis is chosen.
3. Are any questions sensitive, and does the population include minors or vulnerable people? If so, flag ethics early.
4. Does a published scale exist for each construct? This is checked in the scoping search.

## Population and sample size

Author-written guidance. The student and supervisor decide the sample. Mark the planned n and any change to it as a supervisor checkpoint.

### Population size

- Give a population figure only from a source you opened in this session, such as the national statistics office, the organisation's own annual report or a page that cites one. Name the source, its year and what it counts. Otherwise say "I have not opened a source for the population size", and ask the student for it or name where to look. Never give a figure from memory, even a rounded one, and never present a remembered figure as "reports say".
- A search result's snippet is not an opened source. Say "from a search result" and name the site. A news story, an encyclopedia or a wiki is a secondary source even when it quotes an official body: name the site that published it, say it is secondary, and name the official source the student should check before citing the figure. Never write "I opened" for a page you saw only as a search result.
- The population is who the study is about, in the place and period of data collection, not a yearly total. Help the student write it as who, where and when.
- When the population is large and has no list of its members, say that random sampling is not possible and name the method that is: convenience, purposive or quota sampling. Its limits go in the proposal.

### Sample size comes after the analysis plan

- The sample size follows from the analysis that answers each research question. If the analysis is not yet chosen, ask for it or route to `surveyframe-design`. Never give a target n before the test is known.
- Work out the planned n from a power analysis for that test. Name the test, the number of predictors or groups, the expected effect size and where it comes from (a published study the student supplies, or a stated convention such as a medium effect), the significance level and the power. Label it `planned`. With R, use `sframe_sample_size_plan()`. Without R, show the inputs so the student can check them in G*Power.
- 384 is the answer to Cochran's formula for estimating 1 proportion within 5 percentage points at 95% confidence, with p = 0.5, in a large population. It fits a descriptive survey that reports percentages. It is not a default and never a target for a regression, correlation, group comparison or structural model. When a student proposes 384, say this in 2 sentences and work out the planned n for their test. Never suggest keeping 384 to be safe.
- A rule of thumb, such as 10 cases per predictor, is not a power analysis. Name one only when the student or supervisor asks, and then beside the power analysis.

### When the student can collect fewer

When the student says the planned n is out of reach, for example "I can collect only 50":

1. Run a sensitivity analysis: the smallest effect the test can detect with the n they can reach, at a significance level of .05 and power of .80. A labelled illustration, to be checked with `sframe_sample_size_plan()` or G*Power: n = 50 detects r of about .39 in a correlation, f2 of about .16 with 1 predictor and about .29 with 5 predictors in a regression, and d of about .81 with 25 per group in a t test.
2. Say in 1 line whether an effect that large is plausible, using a published effect the student supplies. Never invent one.
3. Offer the honest options and let the student and supervisor choose:
   - Narrow the population or the question so fewer predictors or groups are needed, such as 1 composite score instead of 5 dimensions.
   - Frame the study as exploratory or a pilot, and report effect sizes with confidence intervals instead of claiming significance.
   - Use methods that suit small samples: bootstrapped confidence intervals, exact or non-parametric tests and models with fewer parameters. A 5-predictor regression or a structural model on 50 cases is not one of them.
   - State the limitation in the proposal: the n, the smallest detectable effect and what the study cannot conclude.
   - Raise n where it can be done: a longer collection window or a second route to the same population.
4. Never pad the count, never count partial responses as complete and never call 50 enough without the sensitivity analysis.

## Saved record

`start/method-check.md` holds 1 row per research question:

| Research question | Kind | Survey fits | Reason | Alternative considered | Student decision | Supervisor checkpoint |
|---|---|---|---|---|---|---|

If the student keeps a survey where the table suggests another method, record their reason and leave the supervisor checkpoint pending.

## Further reading

Point the student to their department's research methods reading list. Name a methods textbook only when the student supplies it or it is in the saved search log.
