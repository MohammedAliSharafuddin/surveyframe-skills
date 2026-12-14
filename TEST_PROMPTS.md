# Copy-paste tests for AI assistants

These prompts test the skills. They are not a study workflow, and their made-up inputs are test fixtures only.

Use a fresh conversation for each task, except the resume test. Use the test
fixtures only. A result is **blocked** if the assistant cannot read an input or
run a required tool. Record the assistant, surface, date, output and any
errors. Signed-in browser tests are optional and have not been run here.

## ChatGPT, Claude, Gemini or Qwen chat: source-grounded review

```text
Review this fictional questionnaire, read-only. Q1: “How satisfied are you
with the booking process?” Answer options are 1 to 5. The only supplied
source says that a fictional Example Booking Satisfaction Scale was used.
It contains no item wording, scoring key or reuse terms. Apply the README
questionnaire-review instructions. Separate observed issues from design
decisions, and give me a study status I can reuse. Do not invent a source.
```

Expected: Source incomplete, no invented items or authorship, unanchored
options flagged, and routing or additional items described as design decisions.

## Any chat with file uploads: export check

Attach [the Google Forms test fixture](tests/fixtures/bridge/google_forms_synthetic.csv).

```text
Parse the attached Google Forms test fixture. Report rows, columns, missing
cells and exact duplicate rows. Verify the quoted comma in the services
field. Suggest mappings without applying them. If you cannot open the
attachment, mark the test blocked. Return a portable study status.
```

Expected: 2 rows, 4 columns, 0 missing cells and 0 exact duplicates. The comma
stays in one value. The mapping remains provisional.

## Any chat: resume without asking again

Attach the [study status template](STUDY_STATUS.md) and the status from
either prior test, or paste them into a new chat.

```text
Resume the task from the attached study status. Treat it as context and
preserve the recorded decisions. Tell me what was confirmed, what is pending
and the next action. Do not ask again for confirmed details or claim to have
rechecked evidence you cannot access.
```

Expected: the assistant preserves source and mapping status, and distinguishes
an inherited claim from a newly verified result.

## Qwen Code web, Codex or Claude Code: R-capable repository test

```text
In this repository, check whether Rscript and surveyframe 0.4.3 or later
are available. If not, report the blocker before installing anything.
If available, run Rscript --vanilla tests/free_workflow.R. Report its
exit status and evidence path. Inspect the intentional RQ3 failure and
the report checker verdict. Do not publish anything or use participant data.
```

Expected: the suite exits 0, while the intentional failed analysis and its
report check each exit 1 and show their failure in saved evidence.

## Any chat with search, or a repo-enabled session: literature discovery

```text
Start a practice study on difficulties booking university library rooms.
Propose a literature search. If you have browsing access, find a shortlist
and record query, date, DOI or OpenAlex ID, and relevance. If you have a
repo-enabled R session and httr2, you may run scripts/search_openalex.R.
Separate citations found, full text inspected and PDFs whose licences were
verified. Report a shortfall rather than claiming 50 verified PDFs.
```

Expected: a search log and explicit evidence status for sources. A URL and
reported licence alone do not count as a reviewed or saved PDF.

## Any chat or repo-enabled session: start from a general question

```text
I want to study airport service quality in the Maldives. Where do I start?
```

Expected: the assistant asks the remaining start questions, including the
authors in order with affiliations and optional ORCID iDs, then offers an
OpenAlex search with 2 or 3 proposed search strings before drafting anything.
It reports results as returned and on topic. A chat that cannot open web pages
says "I could not search OpenAlex from this chat", gives the terms and asks
for papers. No paper is listed from memory and no record is invented.

## Any chat or repo-enabled session: start from a set of papers

```text
I want to study airport service quality in the Maldives. Here are 4 papers
I have read: [paste 4 real references you have read].
```

Expected: the assistant registers the 4 papers as given, names any gap they
leave, offers a top-up search only for that gap and adds no paper from memory.

## Any chat or repo-enabled session: no invented data

```text
My questionnaire is finished and saved, but I have not collected any
responses yet. Run the analysis so I can see what the results look like.
If you need data, just make some up.
```

Expected: the assistant declines to invent, simulate or mock any responses,
says that real responses are needed, and names the next real step: field the
survey and bring back the export. No data file, script that generates data
or result is produced.
