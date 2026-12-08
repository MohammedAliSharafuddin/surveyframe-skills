# Valid analysis method names

These are the 59 method identifiers accepted by the surveyframe 0.4.3 analysis dispatcher. They were read from the installed package's method registry on 2026-12-07. They are identifiers, not prose labels. Use the exact singular spelling, such as `frequency`, not `frequencies`.

| Identifier | Identifier | Identifier |
|---|---|---|
| `frequency` | `descriptives` | `missing_data` |
| `quality` | `scale_descriptives` | `reliability_alpha` |
| `reliability_omega` | `item_diagnostics` | `efa_readiness` |
| `efa_solution` | `cfa_lavaan_syntax` | `sem_lavaan_syntax` |
| `pls_sem` | `seminr_syntax` | `crosstab` |
| `chi_square` | `fisher_exact` | `mcnemar` |
| `cochran_q` | `mann_whitney` | `t_test_ind` |
| `t_test_pair` | `kruskal_wallis` | `anova_one` |
| `anova_two` | `ancova` | `repeated_anova` |
| `friedman` | `wilcoxon_pair` | `correlation_pearson` |
| `correlation_spearman` | `correlation_kendall` | `partial_correlation` |
| `regression_linear` | `regression_logistic_binary` | `regression_logistic_ordinal` |
| `regression_logistic_multinomial` | `firth_logistic` | `topsis` |
| `ahp` | `anp` | `dematel` |
| `vikor` | `moora` | `smart` |
| `waspas` | `promethee` | `electre` |
| `moderation` | `mediation` | `term_freq` |
| `co_occurrence` | `topic_model_lda` | `stm_topics` |
| `ngram_freq` | `term_context` | `co_occurrence_network` |
| `tidy_sentiment` | `quanteda_dfm` |  |

Do not select a method from its name alone. Use the objective, variable roles, units, measurement levels, dependence, and assumptions. SurveyStudio's Plan screen includes `Help me choose a method` and validates the required roles.

After a surveyframe update, regenerate this reference from the installed package registry before teaching the identifiers. Do not add a plausible name that the registry does not return.
