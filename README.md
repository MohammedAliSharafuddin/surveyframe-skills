# Surveyframe Skills

**Real data only.** These skills never generate, simulate or fabricate survey responses, datasets or literature records. When a study has no real responses yet, the work stops after the questionnaire and the analysis plan. AI assistants working in this repository read [AGENTS.md](AGENTS.md) first.

If you have only a topic, start with `surveyframe-start`. It asks 4 questions, including the authors and their ORCID iDs, shows where you are among the 12 stages of a survey study and does the next step with you, from the first literature search to the constructs you will measure. You can start with a set of papers you have read, which is the stronger start, or with a general question such as "I want to study airport service quality in the Maldives". From a general question the skill first offers to search OpenAlex, and it says so plainly when it cannot search.

Start with **a questionnaire review**, **a survey export check** or **a literature search**. The first two prompts work with files you attach to browser chat. Use R and Surveyframe when you want to validate an actual `.sframe`, run the declared analysis or render a report from saved evidence.

**Quick links:** [LLM test prompts](TEST_PROMPTS.md) · [Study status template](STUDY_STATUS.md)

## 1. Review a questionnaire in ChatGPT, Claude or Qwen

Copy and paste the whole block. It includes a fictional example questionnaire, so you can try the review without uploading anything. Prompts 1 and 2 were tried in Codex CLI. Tests in ChatGPT, Claude and Qwen web chat are in progress.

```text
Review my questionnaire using only the evidence below. Report the construct,
wording issues, what the source establishes, and what is missing. Separate
observed issues from decisions that depend on the study design. When authorship
is unknown, say “researcher-supplied wording, origin unverified”. Do not edit
the questionnaire or supply substitute items under a published scale name.
End with a short study status I can save.

Fictional example questionnaire:
Purpose: measure satisfaction with library room booking.
Q1: How satisfied are you with the booking process? Options: 1 to 5.
The supplied source says “we administered the Example Booking Satisfaction
Scale” but gives no items, scoring instructions or reuse terms.
```

The expected result is **Source incomplete**. The example scale is fictional. State what the missing source would need to show in a real study. For your own study, replace the example and attach any sources you are authorised to share.

## 2. Check a survey export in browser chat

Export your responses from the survey platform, remove names, email addresses and other identifiers, then attach the de-identified CSV and paste this prompt.

```text
Check the attached survey export. Parse the actual CSV. Report row and
column counts, missing cells and exact duplicate rows. Propose mappings only,
flag uncertainty and leave the input unchanged. If you cannot read the file,
say so. Never create, simulate or extend response data. End with a short
study status I can save.
```

Use only real, de-identified exports you are authorised to share. If you have not collected responses yet, stop after the questionnaire: there is nothing to check until real responses arrive.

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

Use a new output directory for each query. The command saves unreviewed results to `candidates.tsv` and the query, date and counts to `search.tsv`, in OpenAlex relevance order. By default it selects open-access articles and exposes reported PDF locations and licences for screening. Add `--all-access` to keep closed-access articles too, which a search for published scales usually needs. `--dry-run` prints the request address without searching. Read every title before using a result, because a loose search returns off-topic papers. You can set `OPENALEX_API_KEY` in the local environment for your own request budget. Keep the key out of chat, commands you share and version control. [OpenAlex authentication](https://help.openalex.org/api/authentication/)

The search fetches **metadata and candidate PDF links**. The full workflow also needs relevance screening, licence verification for each PDF copy and saved downloads. Screening, licence checks and downloads stay with the researcher. See the [browser starter](BROWSER_START.md) and [test results](VALIDATION.md).

## Upload the browser skill

ChatGPT, Gemini and Claude accept uploaded skills. Download [browser/surveyframe-browser.zip](browser/surveyframe-browser.zip):

- ChatGPT: Plugins, then Skills, then Add, then Upload from your computer. Upload the zip.
- Gemini: Customize, then Skills, then Create, then Upload. Gemini takes no zip, so unzip it, upload `SKILL.md` and add the 10 files in `references/` at the next step. Start each request with `@surveyframe-browser`, because Gemini did not pick the skill on its own in testing. Without uploading, give Gemini the raw links in [Use in Gemini or Qwen without uploading](#use-in-gemini-or-qwen-without-uploading).
- Claude: upload the zip in its skill settings.
- Qwen Chat takes no skills or zip files. Attach `SKILL.md` and the references a request needs, and start with "Follow the attached SKILL.md for this request."

The skill reviews questionnaires, checks item sources, inspects exports, proposes column crosswalks and checks a draft's numbers against results files you upload. It computes no statistic. Steps that need the surveyframe R package end with a hand-off to SurveyStudio or to an AI tool that runs R. Tested on 2026-12-10 with made-up test files. In Gemini with `@surveyframe-browser`, the drafting intake, crosswalk, number check and hand-off passed, and the questionnaire review missed the Source incomplete label. In Qwen Chat with attached files, the review, number check and hand-off passed. Tests in ChatGPT and Claude are in progress.

## Use in Google Colab

Colab deletes its local disk when the runtime resets or a new runtime starts. That loses the cloned skills, the installed R packages and every file outside Google Drive, so keep the study in Drive and run this 1 setup cell first, and again after every reset. Change `STUDY` to your study folder.

```python
# colab_setup.py: run first, and again after every runtime reset
import os, shutil, subprocess
from google.colab import drive

STUDY = "/content/drive/MyDrive/surveyframe/my-study"  # your study folder in Google Drive
SKILLS = "/content/surveyframe-skills"

def run(cmd, check=True):
    print("$", cmd)
    return subprocess.run(cmd, shell=True, check=check).returncode

drive.mount("/content/drive")
if not os.path.isdir(SKILLS):
    run(f"git clone https://github.com/MohammedAliSharafuddin/surveyframe-skills.git {SKILLS}")
if shutil.which("Rscript") is None:
    run("apt-get install -y -q r-base libcurl4-openssl-dev libssl-dev")
run("Rscript -e \"for (p in c('httr2', 'surveyframe')) if (!requireNamespace(p, quietly = TRUE)) "
    "install.packages(p, repos = 'https://cloud.r-project.org')\"")
run(f"cd {SKILLS} && Rscript scripts/doctor.R --check", check=False)
if os.path.isdir(os.path.join(STUDY, "sources")):
    print("Ready. Study folder:", STUDY)
else:
    print("No sources/ folder in", STUDY, "yet. For a new study, create it with:")
    print(f"  Rscript {SKILLS}/skills/surveyframe-start/scripts/new_study.R {STUDY}")
    print("For an existing study, check that STUDY points to its folder in Drive.")
```

Then start Gemini with this prompt:

```text
Read /content/surveyframe-skills/GEMINI.md and the whole of
skills/surveyframe-start/SKILL.md before doing anything, and follow them.
Keep my study folder under /content/drive/MyDrive/surveyframe/.
If a file, folder or package is missing, ask me to run the setup cell
again before trying anything else.
I want to study [your topic].
```

`new_study.R` refuses a Colab study folder outside Drive, and the skills save every search, draft, `.sframe` file and report inside that folder. The files in `tests/fixtures/` are made-up test files for this repository and are never study data.

## Use in Gemini or Qwen without uploading

Gemini web chat cannot open `github.com` file pages, but it can read `raw.githubusercontent.com` links. Paste the raw links, not the GitHub page links:

```text
Read these files in full and follow the first one step by step:
https://raw.githubusercontent.com/MohammedAliSharafuddin/surveyframe-skills/main/skills/surveyframe-start/SKILL.md
https://raw.githubusercontent.com/MohammedAliSharafuddin/surveyframe-skills/main/skills/surveyframe-start/references/first-steps.md
https://raw.githubusercontent.com/MohammedAliSharafuddin/surveyframe-skills/main/skills/surveyframe-start/references/stage-map.md
https://raw.githubusercontent.com/MohammedAliSharafuddin/surveyframe-skills/main/skills/surveyframe-start/references/method-check.md
I want to study [your topic].
```

If the chat says it could not open a link, attach the files instead. Check that it names the search tool it used and writes `DOI not checked` for any DOI it did not open.

## 4. Continue in Surveyframe

| Task | Skill |
|---|---|
| Start from a general question or a set of papers: literature search, problem statement, research questions, method check and constructs | `surveyframe-start` |
| Design and validate a questionnaire with sourced items | `surveyframe-design` |
| Map an exported response file | `surveyframe-bridge` |
| Run a declared analysis and save evidence | `surveyframe-analyse` |
| Prepare a report from saved evidence | `surveyframe-report` |

Copy this prompt into a repo-enabled coding session once the skills are installed.

```text
Find scripts/doctor.R in the surveyframe-skills plugin or a clone of its
repository, run it with --check and tell me what is missing. Ask before
installing anything. Use only the Surveyframe skill that matches my current
task. Keep raw data unchanged and save results under evidence/. Never
generate or simulate data, and stop when a step needs real responses. I prefer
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

Checked on 2026-12-10: the public marketplace route installed the plugin with all 5 skills in an isolated configuration.

Start a fresh Claude Code session in a study folder and ask for one step, such as `Map this Qualtrics export to my surveyframe instrument. Stop for my approval before converting values.`

## Install for Codex

Install the skills for Codex with the skills command:

```sh
npx skills add MohammedAliSharafuddin/surveyframe-skills -a codex
```

Checked on 2026-12-10 from the public repository: the command copies the 5 skill folders to `.agents/skills/` in the current folder. It does not copy `scripts/doctor.R`. Run that check from a clone of this repository before using a skill. Start a fresh Codex session in the study folder.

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
anything without my explicit yes. Keep raw data unchanged. Never generate,
simulate or fabricate responses or literature records. Save every result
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

## Test fixtures

The repository's own tests use small made-up export files in `tests/fixtures/bridge/`, named `*_synthetic.csv`. **They are never study data.** Their source and licence are recorded in [tests/fixtures/bridge/README.md](tests/fixtures/bridge/README.md). They are not study data, the installed skills do not ship them and no skill offers them to a researcher. Output from a dataset bundled with surveyframe is labelled demonstration output and never stands in for a study's results.

## For maintainers: tests

Run these from the repo root. `Rscript tests/smoke.R` runs every script on bundled demos and the test fixtures. `Rscript tests/check_rules.R` checks that every skill carries the real-data rule. `Rscript tests/cases/run_cases.R` scores the 5 [validation cases](tests/cases/README.md). `Rscript --vanilla tests/free_workflow.R` runs the acceptance test from a frozen instrument to a report. These tests are for this repository. A study never runs them.

## Limits

- The researcher approves item wording, column crosswalks, exclusions, amendments, interpretations and the final report.
- The skills do not establish permission to reuse a scale, ethics approval, sampling quality, content validity or causal identification.
- Export layouts vary. A test fixture is not proof that a real export will map correctly.
- A number-provenance pass does not prove that a sentence gives the number the correct meaning.
- APA style and accessibility need visual and substantive review after rendering.
- The declared analysis plan is not called a pre-registration.
- The skills run R on your computer with your own permissions. Install them only from the official repository. `Rscript scripts/doctor.R --check` reports any skill file that differs from the release manifest.

## Script conventions

Every script answers `--help` with its purpose, arguments, the files it writes and its exit codes. Exit 0 means done. Exit 1 means it finished, but something needs the researcher's decision (crosswalk rows to review, analysis warnings, unsupported numbers or a setup item that is missing). Exit 2 means it could not run. `skills/MANIFEST.tsv` lists the size and SHA-256 digest of every skill file. `scripts/build_manifest.R --check` compares an installed copy with it.

## Licence

MIT. See [LICENSE](LICENSE).
