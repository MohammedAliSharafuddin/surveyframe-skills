# Method-choice checks

The declared analysis plan governs the analysis. Use these checks to determine whether its inputs and assumptions are available, not to search for a favourable test.

| Check | Record before running |
|---|---|
| Research question | Exact plan entry and whether it is confirmatory or explicitly exploratory |
| Unit | Respondent, household, organisation, occasion, or other observational unit |
| Dependence | Repeated observations, clusters, pairs, weights, or other design features |
| Outcome | Item or scale ID, stored values, measurement level, and valid range |
| Predictor or group | IDs, reference level, coding, and empty or sparse levels |
| Missingness | Missing codes, amount, pattern, and declared handling |
| Quality | Declared checks, exclusions, and counts before and after exclusions |
| Sample size | Available cases for this analysis, not only the file's total rows |
| Assumptions | The checks relevant to the declared method and what happens if they fail |
| Multiplicity | Planned families, comparisons, and adjustment method |
| Seed | Fixed seed for resampling, imputation, or other stochastic work |

## Stop conditions

- The instrument or responses fail validation.
- The unit or variable meaning is unresolved.
- Stored values do not match the codebook.
- A required variable or design feature is absent.
- The plan asks for a method that is not supported by the available data.
- A proposed deviation has not been recorded as an amendment and approved by the researcher.

When a stop condition occurs, save the evidence and limitation. Do not substitute a different analysis silently.
