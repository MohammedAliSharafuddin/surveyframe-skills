# Try Surveyframe in browser chat

Use the [browser starter](BROWSER_START.md) in ChatGPT, Claude or Qwen to
review a questionnaire or check a synthetic export without installing R.
The [free research workflow](RESEARCH_WORKFLOW.md) shows how to continue
into literature discovery, design, optional OSF preregistration, collection,
analysis and reporting.

# New to R?

You can start without writing R code.

1. Install R from https://cloud.r-project.org/. Keep the default options.
2. Install Claude Code, Codex, or the Claude desktop app with its Code tab. Follow the matching route below.
3. Paste this prompt: `Check my computer with scripts/doctor.R --check. Do not install anything. Then help me design a questionnaire in SurveyStudio. I don't code.`

# surveyframe skills

This free, MIT-licensed skill pack helps survey researchers design, bring in, analyse, and report questionnaire studies with the surveyframe R package. It works after Qualtrics, LimeSurvey, REDCap, Google Forms, SurveyMonkey, and Kobo. It does not replace those collection platforms or call their APIs.

| If you need to | Use |
|---|---|
| Turn objectives and supported item wording into a validated instrument | `surveyframe-design` |
| Map an exported response file to a surveyframe instrument | `surveyframe-bridge` |
| Run the declared analysis plan and save auditable evidence | `surveyframe-analyse` |
| Turn saved evidence into an APA 7 aligned report | `surveyframe-report` |

## Before installing

The skills require R 4.1.0 or later and surveyframe 0.4.3 or later. Quarto is needed for rendered HTML, Word, or PDF reports. The report skill has a plain Markdown fallback.

Nothing in this repository installs an R package without asking. Check the machine first:

```sh
Rscript scripts/doctor.R --check
```

Do not put participant data in a public repository or paste it into chat. Work with local files and keep the raw export unchanged.

## Install for Claude Code

These terminal commands are for a separately installed Claude Code CLI. First run `command -v claude`. If it prints no path, use the Claude Desktop route below instead of these commands.

Add the public marketplace and install the plugin:

```sh
claude plugin marketplace add MohammedAliSharafuddin/surveyframe-skills
claude plugin install surveyframe-skills@surveyframe-skills
```

For a local checkout, from the parent directory:

```sh
claude plugin marketplace add ./surveyframe-skills
claude plugin install surveyframe-skills@surveyframe-skills
```

Start a fresh Claude Code session in a study folder and ask for one step, such as `Map this Qualtrics export to my surveyframe instrument. Stop for my approval before converting values.`

## Install for Codex

Install the skills for Codex with the skills command:

```sh
npx skills add MohammedAliSharafuddin/surveyframe-skills -a codex
```

Start a fresh Codex session in a study folder. Ask it to run `scripts/doctor.R --check` before using a skill.

## Install in the Claude desktop Code tab

Claude Code is built into the Claude desktop Code tab, but its `claude` command may not be on the Code-tab terminal's `PATH`.

1. Open the Claude desktop app and choose the Code tab.
2. Open this repository as the project.
3. Ask in the Code session: `Install the surveyframe-skills plugin from this local repository. Use Claude Desktop's bundled Claude Code plugin installer; do not assume claude is on PATH. Add this repository as a local marketplace, install surveyframe-skills, and report the result.`
4. Close that Code session after installation.
5. Start a new Code session in the study folder. Plugin skills are loaded when the new session starts.

Do not judge the installation from the session that performed it. In the new session, ask Claude to list the 4 surveyframe skills before running one.

Plugin execution in Claude Desktop chat and Cowork is being tested. Do not assume either can run local R or surveyframe. Use the Code tab or open SurveyStudio locally with:

```r
surveyframe::launch_studio()
```

## Give this to your AI

```text
Use the surveyframe skill that matches only my current request. First run
Rscript scripts/doctor.R --check and tell me what is missing. Do not install
anything without my explicit yes. Keep raw data unchanged. Save every result
under evidence/, and do not quote a statistic that is not in saved evidence.
Stop for my approval wherever the skill requires it.
```

## A workflow with clear stops

1. `surveyframe-design` ends with an approved, validated instrument.
2. `surveyframe-bridge` ends with validated responses and an approved crosswalk when data came from another platform.
3. `surveyframe-analyse` ends with a dated evidence directory.
4. `surveyframe-report` ends with a rendered or plain report, a number check, and researcher review.

One request should not silently chain all 4 skills. Each skill says where to stop and which evidence the next skill needs.

## Example data

The bridge examples are author-written synthetic format mimics. They contain no participant data. Their source and licence are recorded in `skills/surveyframe-bridge/references/example-data-sources.md`. Bundled surveyframe demonstrations must also be labelled as demonstration data in outputs.

## Limits

- The researcher approves item wording, column crosswalks, exclusions, amendments, interpretations, and the final report.
- The skills do not establish permission to reuse a scale, ethics approval, sampling quality, content validity, or causal identification.
- Export layouts vary. A synthetic example is not proof that a real export will map correctly.
- A number-provenance pass does not prove that a sentence gives the number the correct meaning.
- APA style and accessibility need visual and substantive review after rendering.
- The declared analysis plan is not called a pre-registration.
- The skills run R on your computer with your own permissions. Install them only from the official repository. `Rscript scripts/doctor.R --check` reports any skill file that differs from the release manifest.

## Script conventions

Every script answers `--help` with its purpose, arguments, the files it writes, and its exit codes. Exit 0 means done. Exit 1 means it finished, but something needs the researcher's decision (crosswalk rows to review, analysis warnings, unsupported numbers, or a setup item that is missing). Exit 2 means it could not run. `skills/MANIFEST.tsv` lists the size and SHA-256 digest of every skill file; `scripts/build_manifest.R --check` compares an installed copy with it.

## Licence

MIT. See [LICENSE](LICENSE).
