# Surveyframe Skills

If you have only a topic, start with `surveyframe-start`. It asks 3 questions, shows where you are among the 12 stages of a survey study and does the next step with you, from the problem statement to the constructs you will measure.

Start with **a questionnaire review**, **a survey export check** or **a literature search**. The first two prompts work with files you attach to browser chat. Use R and Surveyframe when you want to validate an actual `.sframe`, run the declared analysis or render a report from saved evidence.

**Quick links:** [LLM test prompts](TEST_PROMPTS.md) · [Study status template](STUDY_STATUS.md)

To test the pack locally, run these from the repo root: `Rscript tests/smoke.R` runs every script on bundled demos and synthetic exports, `Rscript tests/cases/run_cases.R` scores the 5 [validation cases](tests/cases/README.md) and `Rscript --vanilla tests/free_workflow.R` runs the synthetic study end to end.

## 1. Review a questionnaire in ChatGPT, Claude or Qwen

Copy and paste the whole block. It includes a synthetic example, so you can try it without uploading anything. Prompts 1 and 2 were tried in a Codex CLI simulation. Tests in ChatGPT, Claude and Qwen web chat are in progress.

```text
Review my questionnaire using only the evidence below. Report the construct,
wording issues, what the source establishes, and what is missing. Separate
observed issues from decisions that depend on the study design. When authorship
is unknown, say “researcher-supplied wording, origin unverified”. Do not edit
the questionnaire or supply substitute items under a published scale name.
End with a short study status I can save.

Synthetic example:
Purpose: measure satisfaction with library room booking.
Q1: How satisfied are you with the booking process? Options: 1 to 5.
The supplied source says “we administered the Example Booking Satisfaction
Scale” but gives no items, scoring instructions or reuse terms.
```

The expected result is **Source incomplete**. The example scale is fictional. State what the missing source would need to show in a real study. For your own study, replace the example and attach any sources you are authorised to share.

## 2. Check a survey export in browser chat

Download and attach [the synthetic CSV](skills/surveyframe-bridge/examples/google_forms_synthetic.csv), then paste this prompt. In a repo-enabled Qwen session, it can read that file directly.

```text
Check the attached Google Forms CSV, or read
skills/surveyframe-bridge/examples/google_forms_synthetic.csv if this
repository is open in your workspace. Parse the actual CSV. Report row and
column counts, missing cells and exact duplicate rows. Check that the quoted
comma in the services column stays within one field. Propose mappings only,
flag uncertainty and leave the input unchanged. If you cannot read the file,
say so. End with a short study status I can save.
```

The example has **2 rows, 4 columns, no missing cells and no exact duplicate rows**. Use synthetic or authorised de-identified data in web chat.

## 3. Begin a literature search

Paste this prompt and replace the sample statement with your problem. A browser chat needs search access or sources you supply.

```text
Start a literature search for this research problem: Students report
difficulty booking university library study rooms and the library needs to
know what to improve. Suggest a provisional research contribution and propose
search terms. If search is available, run the search and save an initial
shortlist with query, date, DOI or OpenAlex ID, and relevance. Distinguish
citation metadata, full text read and a PDF with verified reuse terms. If
search is unavailable, give me the search terms and ask for sources.
```

For a reproducible metadata search in an R session with `httr2` and internet access, run from the repository root:

```sh
Rscript scripts/search_openalex.R "university library study room booking student satisfaction" literature/openalex-first 50
```

Use a new output directory for each query. The command saves unreviewed results to `candidates.tsv` and the query, date and counts to `search.tsv`. It selects open-access articles and exposes reported PDF locations and licences for screening. You can set `OPENALEX_API_KEY` in the local environment for your own request budget. Keep the key out of chat, commands you share and version control. [OpenAlex authentication](https://help.openalex.org/api/authentication/)

The search fetches **metadata and candidate PDF links**. The full workflow also needs relevance screening, licence verification for each PDF copy and saved downloads. Screening, licence checks and downloads stay with the researcher. See the [browser starter](BROWSER_START.md) and [test results](VALIDATION.md).

## Upload the browser skill

ChatGPT, Gemini and Claude accept uploaded skills. Download [browser/surveyframe-browser.zip](browser/surveyframe-browser.zip):

- ChatGPT: Plugins, then Skills, then Add, then Upload from your computer. Upload the zip.
- Gemini: Customize, then Skills, then Create, then Upload. Gemini takes no zip, so unzip it, upload `SKILL.md` and add the 10 files in `references/` at the next step. Start each request with `@surveyframe-browser`, because Gemini did not pick the skill on its own in testing.
- Claude: upload the zip in its skill settings.
- Qwen Chat takes no skills or zip files. Attach `SKILL.md` and the references a request needs, and start with "Follow the attached SKILL.md for this request."

The skill reviews questionnaires, checks item sources, inspects exports, proposes column crosswalks and checks a draft's numbers against results files you upload. It computes no statistic. Steps that need the surveyframe R package end with a hand-off to SurveyStudio or to an AI tool that runs R. Tested on 2026-12-10 with synthetic files. In Gemini with `@surveyframe-browser`, the drafting intake, crosswalk, number check and hand-off passed, and the questionnaire review missed the Source incomplete label. In Qwen Chat with attached files, the review, number check and hand-off passed. Tests in ChatGPT and Claude are in progress.

## 4. Continue in Surveyframe

| Task | Skill |
|---|---|
| Start from a topic: problem statement, research questions, method check and constructs | `surveyframe-start` |
| Design and validate a questionnaire with sourced items | `surveyframe-design` |
| Map an exported response file | `surveyframe-bridge` |
| Run a declared analysis and save evidence | `surveyframe-analyse` |
| Prepare a report from saved evidence | `surveyframe-report` |

Copy this prompt into a repo-enabled coding session once the skills are installed.

```text
Find scripts/doctor.R in the surveyframe-skills plugin or a clone of its
repository, run it with --check and tell me what is missing. Ask before
installing anything. Use only the Surveyframe skill that matches my current
task. Keep raw data unchanged and save results under evidence/. I prefer
SurveyStudio if I can do this without writing R. My task is: [replace this line].
```

## Before installing

The skills require R 4.1.0 or later and surveyframe 0.4.3 or later. Quarto is needed for rendered HTML, Word or PDF reports. The report skill has a plain Markdown fallback.

Nothing in this repository installs an R package without asking. Check the machine first from a clone of this repository:

```sh
Rscript scripts/doctor.R --check
```

The installed plugin keeps `scripts/doctor.R` in its own folder. The Codex install copies only the skill folders, so run the check from a clone.

Do not put participant data in a public repository or paste it into chat. Work with local files and keep the raw export unchanged.

## Install for Claude Code

These terminal commands are for a separately installed Claude Code CLI. First run `command -v claude`. If it prints no path, skip these commands and use the Claude Desktop route below.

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

Checked on 2026-12-10: a clean local snapshot passed `claude plugin validate` and installed with all 4 skills in an isolated configuration. The public marketplace route is being tested.

Start a fresh Claude Code session in a study folder and ask for one step, such as `Map this Qualtrics export to my surveyframe instrument. Stop for my approval before converting values.`

## Install for Codex

Install the skills for Codex with the skills command:

```sh
npx skills add MohammedAliSharafuddin/surveyframe-skills -a codex
```

Checked on 2026-12-10 from a clean local snapshot: the command copies the 4 skill folders to `.agents/skills/` in the current folder. It does not copy `scripts/doctor.R`. Run that check from a clone of this repository before using a skill. Start a fresh Codex session in the study folder.

## Install in the Claude desktop Code tab

Claude Code is built into the Claude desktop Code tab, but its `claude` command may not be on the Code-tab terminal's `PATH`.

1. Open the Claude desktop app and choose the Code tab.
2. Open this repository as the project.
3. Ask in the Code session: `Install the surveyframe-skills plugin from this local repository. Use Claude Desktop's bundled Claude Code plugin installer; do not assume claude is on PATH. Add this repository as a local marketplace, install surveyframe-skills and report the result.`
4. Close that Code session after installation.
5. Start a new Code session in the study folder. Plugin skills are loaded when the new session starts.

This route passed on 2026-12-08. Do not judge the installation from the session that performed it. In the new session, ask Claude to list the surveyframe skills before running one.

Plugin execution in Claude Desktop chat and Cowork is being tested. Do not assume either can run local R or surveyframe. Use the Code tab or open SurveyStudio locally with:

```r
surveyframe::launch_studio()
```

## Give this to your AI

```text
Use the surveyframe skill that matches only my current request. First find
scripts/doctor.R in the surveyframe-skills plugin or a clone of its
repository, run it with --check and tell me what is missing. Do not install
anything without my explicit yes. Keep raw data unchanged. Save every result
under evidence/, and do not quote a statistic that is not in saved evidence.
Stop for my approval wherever the skill requires it.
```

## A workflow with clear stops

1. `surveyframe-start` ends with a study folder, research questions, a method check and the constructs to measure.
2. `surveyframe-design` ends with an approved, validated instrument.
3. `surveyframe-bridge` ends with validated responses and an approved crosswalk when data came from another platform.
4. `surveyframe-analyse` ends with a dated evidence directory.
5. `surveyframe-report` ends with a rendered or plain report, a number check and researcher review.

One request should not silently chain all 5 skills. Each skill says where to stop and which evidence the next skill needs.

## Example data

The bridge examples are author-written synthetic format mimics. They contain no participant data. Their source and licence are recorded in `skills/surveyframe-bridge/references/example-data-sources.md`. Bundled surveyframe demonstrations must also be labelled as demonstration data in outputs.

## Limits

- The researcher approves item wording, column crosswalks, exclusions, amendments, interpretations and the final report.
- The skills do not establish permission to reuse a scale, ethics approval, sampling quality, content validity or causal identification.
- Export layouts vary. A synthetic example is not proof that a real export will map correctly.
- A number-provenance pass does not prove that a sentence gives the number the correct meaning.
- APA style and accessibility need visual and substantive review after rendering.
- The declared analysis plan is not called a pre-registration.
- The skills run R on your computer with your own permissions. Install them only from the official repository. `Rscript scripts/doctor.R --check` reports any skill file that differs from the release manifest.

## Script conventions

Every script answers `--help` with its purpose, arguments, the files it writes and its exit codes. Exit 0 means done. Exit 1 means it finished, but something needs the researcher's decision (crosswalk rows to review, analysis warnings, unsupported numbers or a setup item that is missing). Exit 2 means it could not run. `skills/MANIFEST.tsv` lists the size and SHA-256 digest of every skill file. `scripts/build_manifest.R --check` compares an installed copy with it.

## Licence

MIT. See [LICENSE](LICENSE).
