# Surveyframe 0.4.3 free-tier function coverage

Scope: all 220 functions exported by the package freshly installed from the CRAN source tarball. This includes 139 current names and 81 superseded compatibility names. Compared with public Surveyframe Skills commit 877f6e7. All listed functions belong in the free tier, either directly in a workflow, through a reusable helper or as compatibility support.

The audit generated the complete help text and inspected the function objects and source locations programmatically. Coverage below records explicit mentions and direct script calls. A function can also run indirectly through SurveyStudio, the analysis dispatcher or the report engine. Inclusion here does not certify a live test of every function.

Source: https://cran.r-project.org/src/contrib/surveyframe_0.4.3.tar.gz

SHA-256: `ec8295c767dd25dccdd9f3dba735e04a2386efee146508cf0bb9b1428b6cb73f`

## Where AI assists in the free workflow

Start new studies with the problem statement and literature discovery. Save the search, screening decisions and approved sources in a study literature register. Use that register throughout the workflow. Keep retrieved metadata, full text inspected and licensed PDFs verified as separate evidence statuses. If the literature does not support a claim or measurement choice, record the gap and propose a documented extension to the search or an explicitly exploratory decision. New sources enter through the same screening process. For a study that is already underway, start with its existing register and fill only the source gaps relevant to the current task.

| Function family | Exports | Surveyframe and skills work | What AI does |
|---|---:|---|---|
| Entry point, literature discovery and design | 16 | Open the study and build and structurally validate the instrument. The separate OpenAlex script retrieves candidate metadata. | Read the problem and start literature discovery. Confirm author names in order, optional ORCID iDs and affiliations for the instrument metadata. Run a scoping search where available, screen sources and save the approved literature register. Use the approved full text to test the proposed gap, identify constructs and dimensions, and map authorised items to objectives and source locations. Flag overlap, gaps and adaptations for approval. |
| Planning | 3 | Store the declared plan and calculate supported sample-size targets from stated inputs. | Use the screened literature to trace each research question, hypothesis and construct to evidence. Translate the questions into variable roles and recommend methods that fit the design. Explain the assumptions. Ask for consequential inputs such as the smallest meaningful effect, power or precision before calculating and saving the plan. |
| Preview and collection | 6 | Render forms and export standalone HTML or collector files. | Walk through the survey as a respondent, suggest pilot scenarios and guide the researcher through deployment and read-back. State which steps were observed. Leave publication and invitations to the researcher. |
| Responses and inspection | 24 | Check the instrument and data, flag problematic values and preserve a validated input. | Suggest column and value mappings from the actual export and codebook. Explain ambiguous codes and distinguish flags from exclusions. Ask for approval before changing data or applying a new exclusion. |
| Analysis and confidence intervals | 14 | Run declared analyses, score scales and compute estimates, diagnostics and intervals. | Check that the frozen plan and data are ready. Explain estimates, uncertainty, assumptions and failed blocks using saved output. Surface a needed deviation for approval and label exploratory work. |
| Models and reproducible syntax | 14 | Validate model specifications, generate syntax and fit where supported. | Link proposed constructs, indicators and theoretical paths to specific approved sources. Flag new or exploratory relationships. Explain identification or diagnostic issues. Distinguish specification, generated syntax and fitted results. |
| Decision analysis | 6 | Aggregate judgements and compute rankings or sensitivity checks. | Use the approved literature and researcher input to justify alternatives and criteria, make weight assumptions explicit, and explain why a ranking changes. Leave value judgements and weights to the researcher or respondents. |
| Open-text analysis | 5 | Clean text and compute supported term, context and topic outputs. | Suggest and document cleaning choices. Propose interpretations grounded in saved terms and excerpts. Flag identifying details and invite review of ambiguous or contradictory responses. |
| Charts and formatting | 27 | Generate native plots and format APA table cells and labels. | Recommend a chart that answers the question, draft a caption tied to the source result and flag missing labels or misleading axes. |
| Reporting and optional OSF materials | 11 | Generate results, reports, codebooks, reproducible notebooks and registration answers. | Carry confirmed author metadata into the pre-analysis plan, optional OSF answers and report. Draft methods and interpretations from saved evidence. Use the approved literature for background and comparisons, trace empirical claims to the study results, disclose deviations and explain why an optional OSF timestamp helps. Flag unanswered registration fields for the researcher, who decides whether to submit. |
| References | 5 | Store references with the instrument and export the bibliography. The skills can retrieve OpenAlex candidate metadata. | Maintain the literature register started at entry. Carry citation and item locators into the instrument and report. Document any approved search extension, missing instrument wording or uncertain reuse terms. |
| Amendments | 5 | Preserve the instrument baseline and record changes and reasons. | Summarise what changed, what additional sources support it and which questions, items, scores or analyses are affected. Draft the amendment reason and ask the researcher to approve substantive changes. |
| Demos | 3 | Load bundled examples and create runnable notebooks. | Choose a relevant example and explain what the result demonstrates, with clear labels for demonstration data. |
| Superseded names | 81 | Keep existing workflows compatible. | Recognise old names in scripts and recommend the corresponding current function for new work. |
| **Total** | **220** | All package exports remain free. | Use the AI layer for source review, proposals and interpretation. Use Surveyframe for reproducible computation and the researcher for study decisions. |

## Entry points

Open the free no-code Study workflow.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `launch_studio` | Launch the SurveyStudio interface | Named in skill | `R/launch_studio.R:94` |

## Design

Build and validate the instrument. Use advanced constructors only when the design requires them.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `as_sframe` | Coerce to an instrument | Indexed only | `R/accessors.R:555` |
| `launch_builder` | Launch the surveyframe visual survey builder | Indexed only | `R/builder.R:62` |
| `read_sframe` | Read an instrument from a .sframe file | Script call, Named in skill | `R/read_write_sframe.R:1050` |
| `sframe_attention_check` | Define a design-time survey check | Indexed only | `R/sf_check.R:49` |
| `sframe_author` | An author with an optional ORCID iD | Indexed only | `R/authors.R:30` |
| `sframe_branch` | Define a branching rule | Named in skill | `R/sf_branch.R:55` |
| `sframe_choice_set` | Define a reusable choice set | Indexed only | `R/sf_choices.R:111` |
| `sframe_conjoint_design` | Declare a choice-experiment (conjoint) design | Indexed only | `R/conjoint_design.R:145` |
| `sframe_get_study` | The study an instrument serves | Indexed only | `R/study.R:119` |
| `sframe_instrument` | Create a survey instrument object | Named in skill | `R/sf_instrument.R:84` |
| `sframe_item` | Define a survey item | Named in skill | `R/sf_item.R:254` |
| `sframe_sampling_methods` | Sampling methods a study can declare | Indexed only | `R/study.R:78` |
| `sframe_scale` | Define a scored scale | Named in skill | `R/sf_scale.R:95` |
| `validate_sframe` | Validate an instrument object | Script call, Named in skill | `R/validate_sframe.R:448` |
| `write_sframe` | Write an instrument to a .sframe file | Named in skill | `R/read_write_sframe.R:667` |

## Plan

Declare each analysis and record sample-size inputs and rationale.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_plan` | Get the pre-declared analysis plan | Named in skill | `R/accessors.R:239` |
| `sframe_plan<-` | Set the pre-declared analysis plan | Named in skill | `R/accessors.R:309` |
| `sframe_sample_size_plan` | Plan the sample size for an analysis | Indexed only | `R/statistics_reports.R:2999` |

## Preview

Test the respondent journey and support local or researcher-operated Shiny collection.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `preview_survey` | Preview a survey as a respondent sees it | Indexed only | `R/preview_survey.R:37` |
| `run_survey` | Render a survey from an instrument object | Indexed only | `R/render_survey.R:1041` |

## Collect

Export the public form and researcher-owned collector, or embed in a researcher-operated app.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `export_google_sheet` | Export a survey instrument to Google Sheets collection format | Indexed only | `R/google_sheets.R:73` |
| `export_survey` | Export a self-contained static HTML survey | Indexed only | `R/export_static_survey.R:127` |
| `sframe_survey_server` | Shiny module server for an embedded survey | Indexed only | `R/survey_module.R:150` |
| `sframe_survey_ui` | Shiny module UI for an embedded survey | Indexed only | `R/survey_module.R:61` |

## Responses

Validate and audit responses, check quality, or export labelled data.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `export_responses` | Write responses to SPSS or Stata with the labels attached | Named in skill | `R/demo_library.R:573` |
| `read_responses` | Read and validate survey responses | Script call, Named in skill | `R/read_responses.R:134` |
| `read_sheet_responses` | Read survey responses from a Google Sheet | Indexed only | `R/google_sheets.R:165` |
| `sframe_missing_data_results` | Missing-data report | Indexed only | `R/statistics_reports.R:577` |
| `sframe_outlier_results` | Flag univariate and multivariate outliers | Indexed only | `R/statistics_reports.R:745` |
| `sframe_plan_quality` | The quality screen the plan declares | Indexed only | `R/statistics_reports.R:167` |
| `sframe_quality_results` | Generate a data quality report for survey responses | Indexed only | `R/quality_report.R:258` |
| `sframe_response_problems` | Check response values against the codebook | Named in skill | `R/response_problems.R:185` |

## Inspect

Use these accessors to inspect the instrument and save structured diagnostics.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_apa` | Extract APA-formatted result summaries | Script call, Named in skill | `R/accessors.R:636` |
| `sframe_flagged` | Get rows flagged by response-quality checks | Indexed only | `R/accessors.R:653` |
| `sframe_get_attention_checks` | Get response-quality checks | Indexed only | `R/accessors.R:208` |
| `sframe_get_branches` | Get branching rules | Indexed only | `R/accessors.R:195` |
| `sframe_get_choice_sets` | Get choice sets | Indexed only | `R/accessors.R:182` |
| `sframe_get_items` | Get survey items | Indexed only | `R/accessors.R:152` |
| `sframe_get_models` | Get model specifications | Indexed only | `R/accessors.R:222` |
| `sframe_get_scales` | Get survey scales | Indexed only | `R/accessors.R:167` |
| `sframe_id` | Get an instrument component ID | Indexed only | `R/accessors.R:390` |
| `sframe_is_valid` | Test whether validation passed | Script call | `R/accessors.R:487` |
| `sframe_label` | Get an instrument component label | Indexed only | `R/accessors.R:403` |
| `sframe_meta` | Get survey metadata | Indexed only | `R/accessors.R:138` |
| `sframe_missing_columns` | Columns the instrument declares that the responses left out | Indexed only | `R/accessors.R:702` |
| `sframe_notes` | Notes from a validation | Named in skill | `R/study.R:340` |
| `sframe_object` | Recover the validated object | Indexed only | `R/accessors.R:516` |
| `sframe_problems` | Get validation problems | Named in skill | `R/accessors.R:501` |

## Analyse

Run or diagnose the declared analysis. Preserve each result's status, inputs and effective sample size.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `run_analysis_plan` | Run a pre-planned analysis from an instrument's analysis plan | Script call, Named in skill | `R/analysis_plan.R:3047` |
| `score_scales` | Score defined scales from survey responses | Named in skill | `R/score_scales.R:374` |
| `sframe_assumption_results` | Assumption-check report | Indexed only | `R/statistics_reports.R:900` |
| `sframe_descriptives_results` | Descriptive statistics report | Indexed only | `R/statistics_reports.R:466` |
| `sframe_efa_readiness_results` | Check whether scale items are ready for exploratory factor analysis | Named in skill | `R/psychometrics.R:312` |
| `sframe_efa_solution` | Estimate an exploratory factor solution | Indexed only | `R/model_layer.R:654` |
| `sframe_item_results` | Generate item-level diagnostics | Indexed only | `R/psychometrics.R:205` |
| `sframe_posthoc_results` | Post-hoc and pairwise comparison report | Indexed only | `R/statistics_reports.R:1182` |
| `sframe_reliability_results` | Estimate scale reliability from item responses | Named in skill | `R/psychometrics.R:39` |
| `sframe_validity_results` | Validity report for construct models | Named in skill | `R/statistics_reports.R:2786` |

## Confidence interval

Report the matching effect estimate and interval with method, assumptions and effective sample.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_bootstrap_ci` | Percentile bootstrap confidence interval for a statistic | Indexed only | `R/bootstrap_ci.R:101` |
| `sframe_cohens_d_ci` | Bootstrap confidence interval for Cohen's d | Indexed only | `R/bootstrap_ci.R:152` |
| `sframe_cramers_v_ci` | Confidence interval for Cramer's V | Indexed only | `R/bootstrap_ci.R:208` |
| `sframe_eta_sq_ci` | Confidence interval for eta squared | Indexed only | `R/bootstrap_ci.R:282` |

## Models and syntax

Specify and validate a model, generate reproducible syntax and distinguish syntax from fitted results.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_add_model` | Add a model specification to an instrument | Indexed only | `R/model_layer.R:593` |
| `sframe_construct` | Define a latent or composite construct | Indexed only | `R/model_layer.R:162` |
| `sframe_covariance` | Define a covariance between constructs | Indexed only | `R/model_layer.R:225` |
| `sframe_indirect_effect` | Define an indirect effect path | Indexed only | `R/model_layer.R:250` |
| `sframe_model_json` | Serialise a model specification to JSON | Indexed only | `R/model_layer.R:566` |
| `sframe_model_outline` | Create a model reporting template | Indexed only | `R/model_layer.R:1359` |
| `sframe_model_spec` | Create a surveyframe model specification | Indexed only | `R/model_layer.R:296` |
| `sframe_path` | Define a structural path between constructs | Indexed only | `R/model_layer.R:201` |
| `sframe_syntax_cfa` | Generate lavaan CFA syntax from an instrument or a declared model | Indexed only | `R/model_layer.R:865` |
| `sframe_syntax_efa` | Generate EFA planning syntax | Indexed only | `R/model_layer.R:813` |
| `sframe_syntax_pls` | Generate seminr PLS-SEM syntax | Indexed only | `R/model_layer.R:1117` |
| `sframe_syntax_result` | The R code behind an analysis result | Indexed only | `R/analysis_syntax.R:405` |
| `sframe_syntax_sem` | Generate lavaan CB-SEM syntax | Indexed only | `R/model_layer.R:972` |
| `sframe_validate_model` | Validate a surveyframe model specification | Indexed only | `R/model_layer.R:369` |

## Decision analysis

Prepare decision inputs, preserve aggregation and uncertainty, and check ranking sensitivity.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_aggregate_judgements` | Aggregate individual judgement matrices | Indexed only | `R/decision_data.R:464` |
| `sframe_assemble_pairwise` | Assemble per-respondent comparison matrices | Indexed only | `R/decision_data.R:216` |
| `sframe_collected_weights` | Criterion weights collected from respondents | Indexed only | `R/decision_data.R:601` |
| `sframe_decision_options` | Normalise the decision options of a research question in the plan | Indexed only | `R/decision_data.R:903` |
| `sframe_rated_matrix` | Build a performance matrix from rated matrix items | Indexed only | `R/decision_data.R:706` |
| `sframe_sensitivity_analysis` | Test how far a decision ranking moves when the weights are perturbed | Indexed only | `R/decision_sensitivity.R:90` |

## Text analysis

Analyse open responses with documented cleaning and attribution. Review privacy before exporting excerpts.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_clean_text` | Clean open-ended text responses for analysis | Indexed only | `R/text_analysis.R:144` |
| `sframe_extract_quotes` | Extract representative quotes for each STM topic | Indexed only | `R/text_analysis.R:750` |
| `sframe_ngram_frequency` | N-gram frequency for open-ended text | Indexed only | `R/text_analysis.R:834` |
| `sframe_term_context` | Keyword-in-context concordance for open-ended text | Indexed only | `R/text_analysis.R:915` |
| `sframe_term_frequency` | Term frequency for open-ended text | Indexed only | `R/text_analysis.R:214` |

## Chart

Save the appropriate chart beside the data or result it represents. Apply the theme as a helper.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_plot_cooccurrence` | Term co-occurrence heatmap | Indexed only | `R/plots.R:652` |
| `sframe_plot_cooccurrence_network` | Term co-occurrence network plot | Indexed only | `R/plots.R:3026` |
| `sframe_plot_correlation_matrix` | Correlation matrix heatmap | Indexed only | `R/plots.R:1797` |
| `sframe_plot_decision_ranking` | Ranked dot plot for a decision-family result | Indexed only | `R/plots.R:1297` |
| `sframe_plot_dematel_influence` | Prominence-relation scatter for a DEMATEL result | Indexed only | `R/decision_dematel.R:348` |
| `sframe_plot_descriptives` | Distribution shape by variable, standardised | Indexed only | `R/plots.R:2239` |
| `sframe_plot_efa_loadings` | Loadings heatmap from a fitted EFA solution | Indexed only | `R/plots.R:1619` |
| `sframe_plot_efa_scree` | Scree plot from an EFA readiness report | Indexed only | `R/plots.R:1567` |
| `sframe_plot_electre_graph` | Outranking graph for an ELECTRE I result | Indexed only | `R/plots.R:1368` |
| `sframe_plot_group_comparison` | Group-comparison boxplot | Indexed only | `R/plots.R:2345` |
| `sframe_plot_interaction` | Two-way ANOVA interaction plot | Indexed only | `R/plots.R:2408` |
| `sframe_plot_likert_matrix` | Grouped diverging chart for a Likert matrix question | Indexed only | `R/plots.R:1070` |
| `sframe_plot_likert_scale` | Grouped diverging chart for a scale's Likert items | Indexed only | `R/plots.R:1122` |
| `sframe_plot_missingness` | Missing-data report plot: missingness rate by item | Indexed only | `R/plots.R:1985` |
| `sframe_plot_ngram_frequency` | N-gram-frequency plot: horizontal bar | Indexed only | `R/plots.R:618` |
| `sframe_plot_paired_comparison` | Paired-comparison slope plot | Indexed only | `R/plots.R:2490` |
| `sframe_plot_quality` | Quality report plot: straight-lining flag rate by scale | Indexed only | `R/plots.R:1849` |
| `sframe_plot_regression_diagnostics` | Regression diagnostic plots for a regression_linear result | Indexed only | `R/plots.R:1492` |
| `sframe_plot_reliability` | Reliability plot: alpha and omega by scale | Indexed only | `R/plots.R:1679` |
| `sframe_plot_sentiment` | Sentiment plot: diverging bar, or a positive/negative comparison cloud | Indexed only | `R/plots.R:3175` |
| `sframe_plot_term_frequency` | Term-frequency plot: horizontal bar or word cloud | Indexed only | `R/plots.R:479` |
| `sframe_plot_topics` | Topic-model top-terms plot: faceted bars, one facet per topic | Indexed only | `R/plots.R:2912` |
| `sframe_plot_validity` | Validity report plot: composite reliability and AVE by construct | Indexed only | `R/plots.R:1932` |
| `sframe_plot_variable_distribution` | Raw-variable distribution panels: histogram, boxplot and Q-Q | Indexed only | `R/plots.R:2819` |
| `theme_surveyframe` | surveyframe brand theme for ggplot2 | Indexed only | `R/plots.R:216` |

## Report

Use the native evidence-backed outputs, codebooks and optional registry preparation.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `render_report` | Render a reproducible survey report | Named in skill | `R/reporting.R:498` |
| `render_results` | Render analysis results to a formatted HTML report | Indexed only | `R/analysis_plan.R:3287` |
| `sframe_analysis_qmd` | Write a Quarto analysis notebook for any instrument | Indexed only | `R/demo_library.R:872` |
| `sframe_codebook` | Generate a survey codebook from an instrument object | Indexed only | `R/reporting.R:122` |
| `sframe_format_result` | Render one analysis result as the report does | Named in skill | `R/render_result.R:52` |
| `sframe_registration_answers` | Answers for a registry's preregistration form | Named in skill | `R/registration.R:55` |
| `sframe_report_data` | Build the inputs of a report's sections | Indexed only | `R/report_sections.R:50` |
| `sframe_report_section` | Print 1 section of a report | Indexed only | `R/report_sections.R:140` |
| `sframe_report_source` | Recompute and check a report source folder | Indexed only | `R/report_source.R:200` |
| `sframe_save_figures` | Save the charts from an analysis plan as files | Indexed only | `R/figures.R:121` |
| `sframe_show` | Show a file surveyframe wrote | Indexed only | `R/show.R:29` |

## References

Attach verified references to the study and export its bibliography.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `read_bibtex` | Read references from BibTeX | Indexed only | `R/references.R:235` |
| `sframe_add_references` | Add references to an instrument | Named in skill | `R/references.R:493` |
| `sframe_bibliography` | Write a bibliography as CSL-JSON | Indexed only | `R/references.R:573` |
| `sframe_get_references` | List an instrument's references | Indexed only | `R/references.R:543` |
| `sframe_reference` | Create a reference | Indexed only | `R/references.R:85` |

## Amendments

Record approved changes, preserve the baseline and carry deviations into the report.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `amend_sframe` | Record an amendment to an instrument | Indexed only | `R/amendments.R:551` |
| `sframe_drop_items` | Drop items from scales or models | Indexed only | `R/drop_items.R:38` |
| `sframe_get_amendments` | Read an instrument's amendment log | Indexed only | `R/amendments.R:733` |
| `sframe_item_flags` | Items past the usual cut-offs in a measurement result | Indexed only | `R/item_flags.R:118` |
| `sframe_link_git_commit` | Link an instrument to its current Git commit | Indexed only | `R/git_link.R:72` |

## Demo

Teach and test through bundled examples, with demonstration-data labels.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_demo` | Load one bundled demo | Script call | `R/demo_library.R:247` |
| `sframe_demo_qmd` | Copy a demo's Quarto notebook so you can run and change it | Indexed only | `R/demo_library.R:791` |
| `sframe_list_demos` | List the bundled demos | Indexed only | `R/demo_library.R:155` |

## SurveyStudio helpers

Use consistently for native APA table cells and column labels.

| Function | Package help title | Current explicit coverage | CRAN source |
|---|---|---|---|
| `sframe_apa_cells` | Format a result table's cells as an APA 7 report prints them | No direct reference | `R/apa_format.R:158` |
| `sframe_apa_col_labels` | Format a result table's cells as an APA 7 report prints them | No direct reference | `R/apa_format.R:261` |

## superseded

Recognise existing calls and teach the current equivalent for new work.

| Compatibility function | Current function called | Source |
|---|---|---|
| `add_model` | `sframe_add_model` | `R/superseded.R:210` |
| `add_references` | `sframe_add_references` | `R/superseded.R:364` |
| `amendment_log` | `sframe_get_amendments` | `R/superseded.R:385` |
| `analysis_syntax` | `sframe_syntax_result` | `R/superseded.R:567` |
| `assumption_report` | `sframe_assumption_results` | `R/superseded.R:490` |
| `bootstrap_ci` | `sframe_bootstrap_ci` | `R/superseded.R:504` |
| `cfa_lavaan_syntax` | `sframe_syntax_cfa` | `R/superseded.R:532` |
| `cfa_syntax` | `sframe_syntax_cfa` | `R/superseded.R:539` |
| `clean_text_responses` | `sframe_clean_text` | `R/superseded.R:574` |
| `codebook_report` | `sframe_codebook` | `R/superseded.R:623` |
| `cohens_d_ci` | `sframe_cohens_d_ci` | `R/superseded.R:511` |
| `cramers_v_ci` | `sframe_cramers_v_ci` | `R/superseded.R:518` |
| `descriptives_report` | `sframe_descriptives_results` | `R/superseded.R:483` |
| `efa_report` | `sframe_efa_readiness_results` | `R/superseded.R:462` |
| `efa_solution` | `sframe_efa_solution` | `R/superseded.R:469` |
| `efa_syntax` | `sframe_syntax_efa` | `R/superseded.R:560` |
| `eta_sq_ci` | `sframe_eta_sq_ci` | `R/superseded.R:525` |
| `export_static_survey` | `export_survey` | `R/superseded.R:399` |
| `extract_quotes` | `sframe_extract_quotes` | `R/superseded.R:602` |
| `item_report` | `sframe_item_results` | `R/superseded.R:455` |
| `launch_builder_demo` | `launch_builder`, `sframe_demo` | `R/superseded.R:651` |
| `launch_dashboard` | `launch_studio` | `R/superseded.R:683` |
| `launch_dashboard_demo` | `launch_studio` | `R/superseded.R:709` |
| `launch_studio_demo` | `launch_studio` | `R/superseded.R:661` |
| `link_git_commit` | `sframe_link_git_commit` | `R/superseded.R:378` |
| `missing_data_report` | `sframe_missing_data_results` | `R/superseded.R:434` |
| `model_json` | `sframe_model_json` | `R/superseded.R:224` |
| `model_report_template` | `sframe_model_outline` | `R/superseded.R:231` |
| `ngram_frequency` | `sframe_ngram_frequency` | `R/superseded.R:588` |
| `outlier_report` | `sframe_outlier_results` | `R/superseded.R:441` |
| `posthoc_report` | `sframe_posthoc_results` | `R/superseded.R:497` |
| `preview_demo` | `preview_survey` | `R/superseded.R:669` |
| `quality_report` | `sframe_quality_results` | `R/superseded.R:427` |
| `reliability_report` | `sframe_reliability_results` | `R/superseded.R:448` |
| `render_result` | `sframe_format_result` | `R/superseded.R:616` |
| `render_survey` | `run_survey` | `R/superseded.R:392` |
| `sample_size_plan` | `sframe_sample_size_plan` | `R/superseded.R:350` |
| `sem_lavaan_syntax` | `sframe_syntax_sem` | `R/superseded.R:546` |
| `seminr_syntax` | `sframe_syntax_pls` | `R/superseded.R:553` |
| `sensitivity_analysis` | `sframe_sensitivity_analysis` | `R/superseded.R:609` |
| `sf_apa` | `sframe_apa` | `R/superseded.R:308` |
| `sf_branch` | `sframe_branch` | `R/superseded.R:154` |
| `sf_branches` | `sframe_get_branches` | `R/superseded.R:266` |
| `sf_check` | `sframe_attention_check` | `R/superseded.R:161` |
| `sf_checks` | `sframe_get_attention_checks` | `R/superseded.R:252` |
| `sf_choice_sets` | `sframe_get_choice_sets` | `R/superseded.R:273` |
| `sf_choices` | `sframe_choice_set` | `R/superseded.R:140` |
| `sf_conjoint_design` | `sframe_conjoint_design` | `R/superseded.R:168` |
| `sf_construct` | `sframe_construct` | `R/superseded.R:175` |
| `sf_covariance` | `sframe_covariance` | `R/superseded.R:189` |
| `sf_flagged` | `sframe_flagged` | `R/superseded.R:315` |
| `sf_id` | `sframe_id` | `R/superseded.R:294` |
| `sf_indirect` | `sframe_indirect_effect` | `R/superseded.R:196` |
| `sf_instrument` | `sframe_instrument` | `R/superseded.R:126` |
| `sf_is_valid` | `sframe_is_valid` | `R/superseded.R:329` |
| `sf_item` | `sframe_item` | `R/superseded.R:133` |
| `sf_items` | `sframe_get_items` | `R/superseded.R:238` |
| `sf_label` | `sframe_label` | `R/superseded.R:301` |
| `sf_meta` | `sframe_meta` | `R/superseded.R:280` |
| `sf_missing_columns` | `sframe_missing_columns` | `R/superseded.R:343` |
| `sf_model` | `sframe_model_spec` | `R/superseded.R:203` |
| `sf_models` | `sframe_get_models` | `R/superseded.R:259` |
| `sf_object` | `sframe_object` | `R/superseded.R:336` |
| `sf_path` | `sframe_path` | `R/superseded.R:182` |
| `sf_plan` | `sframe_plan` | `R/superseded.R:287` |
| `sf_plan<-` | `sframe_plan<-` | `R/superseded.R:676` |
| `sf_problems` | `sframe_problems` | `R/superseded.R:322` |
| `sf_reference` | `sframe_reference` | `R/superseded.R:357` |
| `sf_scale` | `sframe_scale` | `R/superseded.R:147` |
| `sf_scales` | `sframe_get_scales` | `R/superseded.R:245` |
| `sframe_demo_data` | `sframe_demo` | `R/superseded.R:637` |
| `sframe_demos` | `sframe_list_demos` | `R/superseded.R:630` |
| `sframe_export_labelled` | `export_responses` | `R/superseded.R:420` |
| `sframe_input_types_demo_data` | `sframe_demo` | `R/superseded.R:644` |
| `sframe_references` | `sframe_get_references` | `R/superseded.R:371` |
| `survey_module_server` | `sframe_survey_server` | `R/superseded.R:413` |
| `survey_module_ui` | `sframe_survey_ui` | `R/superseded.R:406` |
| `term_context` | `sframe_term_context` | `R/superseded.R:595` |
| `term_frequency` | `sframe_term_frequency` | `R/superseded.R:581` |
| `validate_model` | `sframe_validate_model` | `R/superseded.R:217` |
| `validity_report` | `sframe_validity_results` | `R/superseded.R:476` |
