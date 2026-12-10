# The topic route

Author-written guidance for students who have a topic and nothing else. Do 1 step per reply, in this order, and save each step's file in the study folder. Skip a step the status file already records as done.

The worked example throughout is synthetic: a student interested in how first-year students use the campus library.

## Step 1. Problem statement

What it is: 3 to 5 sentences on what is happening and why it is a problem or an open question. 1 sentence names who is affected.

Template for the student to fill:

1. Context: In [setting], [group] [does or experiences something].
2. Problem: However, [what is unclear, going wrong or unknown].
3. Consequence: This matters because [who is affected and how].
4. Purpose: This study will [describe, compare or explain] [what] among [whom].

Synthetic example: "The university library added group study rooms in 2025. Staff do not know which first-year students use them or why others do not. Without this, the library cannot plan its spending. This study will describe library use among first-year students and the reasons for non-use."

Offer the template and up to 2 options built from the student's own words, labelled AI-assisted. The student writes the final version.

Saved file: `start/problem-statement.md`.

## Step 2. Research questions

What they are: the 2 to 4 questions the study will answer. Each must be answerable with data the student can collect.

3 common kinds:

| Kind | Asks | Synthetic example |
|---|---|---|
| Descriptive | How much, how many or how often | How often do first-year students use the library's study rooms? |
| Comparative | Do groups differ | Does study room use differ between students who live on campus and those who commute? |
| Relational | Do 2 things go together | Is study room use related to students' sense of belonging at university? |

Check each question: it names 1 population, it names what is measured and it can be answered by the planned method. Mark the questions as a supervisor checkpoint.

Saved file: `start/research-questions.md`.

## Step 3. Method check

Run [method-check.md](method-check.md) on the research questions.

Saved file: `start/method-check.md`.

## Step 4. Constructs

What a construct is: an idea that cannot be observed directly and is measured through several questions, such as sense of belonging or academic stress. Simple facts such as age, year of study or number of library visits are measured with 1 question and are not constructs.

For each research question list:

| Research question | Constructs | Simple facts | Definition in 1 sentence | Source of the definition |
|---|---|---|---|---|

The definition's source is a paper the student supplied, a candidate from the search log or `AI-assisted, to check`.

Saved file: `start/constructs.md`.

## Step 5. Scoping search

What it is: a first search for published studies and existing scales for each construct. Reusing a published scale is usually better than writing new items, because it has evidence behind it.

If R runs in this session, use the pack's `scripts/search_openalex.R` with 1 construct and population per search:

```
Rscript scripts/search_openalex.R "sense of belonging scale university students" sources/search/belonging 25
```

It writes `candidates.tsv` and `search.tsv`. Its PDF and licence fields are unverified. If R or internet access is missing, ask the student to supply papers from their library database and record that the search was manual.

For each construct, record up to 3 candidate scales from the saved results or the student's papers, each marked `candidate, source not yet read`. Name no scale that is not in a saved file.

Saved file: `start/scale-candidates.md`, with the search files under `sources/search/`.

Next: the student reads the candidates and confirms which fit. Stage 5 then goes to `surveyframe-design`.
