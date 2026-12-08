# Browser starter validation

Tested with surveyframe 0.4.3.

| Check | Result |
|---|---|
| Synthetic export | Parsed in R and in a fresh Codex CLI simulation. Two rows, four columns, no missing cells and no duplicate rows. The quoted comma remained in one field. |
| Incomplete instrument source | Fresh Codex CLI simulation reported `Source incomplete`, retained the candidate wording and requested the source instrument and scoring rules. |
| Analysis and reporting | The `likert_scale` demo saved five analysis results. Direct Markdown and Quarto HTML rendering each passed the check for 15 unique numeric tokens and five saved APA sentences. |
| Optional OSF preparation | The `first_survey` demo generated 29 OSF answers and wrote a Markdown file locally. No registration was submitted. |

The browser examples were simulated in Codex CLI. Compatibility with individual
ChatGPT, Claude and Qwen web sessions is open for testing.
