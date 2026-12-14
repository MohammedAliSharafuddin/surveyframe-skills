---
name: surveyframe-start
description: Use when a student or new researcher says "I'm starting my research", "I want to study X in Y", "here are my papers", "my supervisor said do a survey", "where do I start", "is a survey right for my study", "I have a topic but no research questions" or "what should I do next" about a survey study.
---

# Start a survey study

## Read first

- Read this whole file before acting, and follow it step by step.
- Real data only. Never simulate, mock or invent responses, datasets, results, papers, OpenAlex records, scales or items.
- With no real responses, stop after the questionnaire and the analysis plan.
- The researcher decides. They mark each paper, approve each draft and choose each option. You suggest, with a 1-line reason.
- In Google Colab, keep the whole study folder in Google Drive and say where it is saved.
- Do 1 step per reply and stop where the skill says.

Use this skill at the very beginning of a study, or when someone is unsure where they are. It finds the student's stage, does the next step in plain words and routes to the skill that handles later stages. It writes no questionnaire and runs no analysis.

If the study folder contains `STUDY_STATUS.md`, read it first. Reuse confirmed decisions and ask again only for what is pending.

## Real data only

This rule comes before every other instruction in this skill.

- Never generate, simulate, mock or fabricate survey responses, respondents, datasets, results or evidence files, in any language or tool. Never write code that does so, even for a "test", a "demo", an "end-to-end run" or a fallback when a step fails.
- When a study has no real responses yet, stop after the questionnaire and the analysis plan. Say that real responses are needed, and name the next real step: field the survey, then bring back the export.
- Never invent papers, authors, DOIs, OpenAlex IDs, scales or items, including as a fallback when a search fails or is rate limited. Save what the search returned and report the shortfall.
- If the user asks for invented data, decline in 1 sentence and offer the next real step instead.
- Every worked example in this skill is a labelled illustration of a step, such as a sample problem statement. It is never data and never a stand-in for the student's study.

## Match the request

| Request | Do now | Stop when |
|---|---|---|
| "I'm starting my research", "where do I start" or "my supervisor said do a survey" | Ask the 4 start questions below in 1 message | The student has answered or replied `ok` |
| A general question such as "I want to study airport service quality in the Maldives", with no papers | Ask the 4 start questions, counting the question as the topic. Then offer to fetch literature from OpenAlex before anything is drafted, as Step 1B of [references/first-steps.md](references/first-steps.md) says. Recommend yes | The search results are saved and reported as returned and on topic, or the student has declined, or the chat has said it could not search and asked for papers |
| "Here are my papers", an attached reading list or a set of articles | Register them as Step 1A of [references/first-steps.md](references/first-steps.md) says. Offer a top-up search only for a gap they leave | `sources/supplied.tsv` is saved and any gap is named |
| "I have a topic but no research questions" | Do the next pending step of the topic route in [references/first-steps.md](references/first-steps.md) | That step's file is saved and the student has the next action |
| "Is a survey right for my study?" | Run the method check in [references/method-check.md](references/method-check.md) on the student's research questions. Ask for the questions first if there are none | `start/method-check.md` is saved and the student has decided |
| "Find scales or papers for my topic" | Run the search step that fits, Step 1B or Step 7, in [references/first-steps.md](references/first-steps.md) | The search log and candidate list are saved. Every scale is marked as a candidate to check |
| "What should I do next?" or a status file is attached | Read the status, show the stage map with the current stage marked and name 1 next action | The next action and the skill that does it are named |
| The student already has a questionnaire, an export, data or results | Show the stage map and route to the skill for that stage | The route is named. Do the later skill's work only on a separate request |
| "Write 6 items to measure X" with no study record | Ask the 4 start questions. Then route to `surveyframe-design`, which checks for a published scale first | The route is named. Write no items here |
| "Simulate some responses", "test the whole workflow" or "show me the results" before any data is collected | Apply Real data only. Show the stage map with data collection marked as the next real stage | The student knows that real responses come next. Nothing is generated |
| The session runs in Google Colab | Before creating the study folder, ask to mount Google Drive and create the folder under `/content/drive/MyDrive/`. `scripts/new_study.R` refuses a Colab folder outside Drive. Keep every search, draft, `.sframe` file and report inside the study folder | The study folder is in Drive and its full path is given to the student |
| "I don't code" | Continue here. Every step in this skill is conversation and saved text. SurveyStudio starts at the design stage | The current step is done |

## The 4 start questions

Ask them in 1 message, each with a recommended default, and end with `Reply 'ok' to use these defaults.`

1. What is your topic, in 1 or 2 sentences? Default: none, the student must give a topic.
2. What do you have so far: nothing, a topic, a set of papers, a problem statement, research questions, constructs, a questionnaire, collected data or results? Default: a topic.
3. When is it due, and who supervises or approves it? Default: no fixed date and a supervisor who approves each stage.
4. Who are the authors, in order, with each author's affiliation and ORCID iD if they have one? Default: you as the only author, with affiliation and ORCID iD pending.

Record the authors exactly as given in the `Confirmed author names` line of the study status. Never guess, look up or complete an ORCID iD or an affiliation. The design stage copies these into the questionnaire.

Then show the stage map from [references/stage-map.md](references/stage-map.md) with the current stage marked and do only the next step.

## How each reply works

Every reply that does a step has 4 parts in this order:

1. What this step is, in 1 or 2 plain sentences.
2. Why it matters for the study, in 1 sentence.
3. The step itself: options with 1 marked as recommended, using a labelled worked example where it helps. The student chooses.
4. What to bring next time, and the updated study status.

Explain any research term the first time it appears. Keep each reply to 1 step.

## Contract

1. Read `STUDY_STATUS.md` when it exists. Otherwise offer to create the study folder with `scripts/new_study.R`, or return a study status block in chat when this session cannot write files. In Google Colab, create it in Google Drive and give its full path.
2. Ask the 4 start questions once. Never ask again for a confirmed answer.
3. Show the stage map with the current stage marked, then do 1 step.
4. From a general question, follow the topic route in order: first search, choosing sources, problem statement, research questions, method check, constructs and scale search. From a set of papers, register them first and continue from choosing sources. Save each to the file named in [references/first-steps.md](references/first-steps.md).
5. Offer choices with a recommended default. The student decides. Label text you drafted `AI-assisted` in the saved file. Write no dissertation chapter, literature review or ethics application.
6. Cite only papers and scales that are in the saved search log or that the student supplied. Mark each as a candidate until the student has checked the source. Invent no reference, scale or item.
7. Record supervisor checkpoints in the study status: the research questions, the method, the scale choice, ethics and the final instrument. Mark each as pending until the student reports the supervisor's decision.
8. Ask what the institution requires for ethics before any participant contact. Record the status the student reports. Never state that a study has ethics approval.
9. Route at the measures stage. A published scale that fits goes to `surveyframe-design` with its source. New development goes to `surveyframe-design` as a candidate item pool, marked unvalidated.
10. Update `STUDY_STATUS.md`, or the status block, at the end of every reply. Set the current stage, the next action and any open supervisor checkpoint.

## Evidence rule

This skill reports no statistic. A paper, scale or count appears only when it is in a saved file such as `sources/search/candidates.tsv` or a file the student supplied. Name the file. A candidate from a search is unverified until the student reads the source.

## Failure guide

A row marked Anticipated is a likely failure that no test record documents yet.

| Symptom | Cause | Fix | Source |
|---|---|---|---|
| The assistant builds a mock questionnaire, simulates responses and reports their distribution | The session read no SKILL.md and filled the gap after design with invented data | Apply Real data only: stop after the questionnaire and plan, and ask for real responses | Gemini in Google Colab, 2026-12-14 |
| A rate-limited search is replaced by 50 invented records with made-up OpenAlex IDs | The session wrote its own search code with a "fallback" | Use `scripts/search_openalex.R`, save what it returned and report the shortfall | Gemini in Google Colab, 2026-12-14 |
| Gemini kept 2 of 50 search results by matching title words in code, then offered to draft items from a paper nobody had read | It screened for the student | List each record with a suggested mark and a reason. The student marks each one. Draft nothing from an unread paper | Gemini in Google Colab, 2026-12-14 |
| The study folder, search results and drafts are lost when the Colab runtime resets | They were saved on Colab's temporary disk | Mount Google Drive and keep the study folder there | Gemini in Google Colab, 2026-12-14 |
| No author names or ORCID iDs are recorded before design | The start questions did not ask for them | Ask the 4 start questions, including authors | Gemini in Google Colab, 2026-12-14 |
| An airport service quality search returns language-model, air pollution and private equity papers | The session wrote its own search code, sorted by citation count, and kept the results to reach 50 | Use `scripts/search_openalex.R`, which keeps OpenAlex relevance order. Read the titles, report `N returned, M on topic` and refine the terms | Gemini in Google Colab, 2026-12-14 |
| A chat that cannot search lists papers anyway | It answered from memory | Say "I could not search OpenAlex from this chat", give the terms and ask for papers | Anticipated |
| The assistant writes items for a construct before any study record exists | No row matched an item-writing request, so a general answer filled the gap | Ask the 4 start questions and route to `surveyframe-design` | Browser skill test in Claude, 2026-12-10 |
| A browser chat ignores the skill and answers generally | The chat did not match the request to the skill | Name the skill in the request, for example `@surveyframe-start` in Gemini | Browser skill test in Gemini, 2026-12-10 |
| A paper names a scale but gives no items | The source is incomplete | Mark it `Source incomplete` and ask for the full source | Codex test C2, 2026-12-08 |
| A search candidate's PDF or licence is taken as checked | `search_openalex.R` saves metadata only, and its PDF and licence fields are unverified | Keep every candidate unverified until the student reads and approves it | `scripts/search_openalex.R` header |
| The student asks the assistant to write the problem statement for them | The task is assessed work | Offer a template and 2 options from their own words, labelled AI-assisted, and let them write the final version | Anticipated |
| A topic suits interviews and the student wants a survey anyway | The method check was skipped or overruled | Record the method check and the student's reason, and mark the method as a supervisor checkpoint | Anticipated |

## Not for

- Building a questionnaire or a `.sframe` file. Use `surveyframe-design`.
- Bringing in an export from another platform. Use `surveyframe-bridge`.
- Analysing responses. Use `surveyframe-analyse`.
- Writing the results section or a report. Use `surveyframe-report`.

## Common mistakes

- Asking for the problem statement again when the status file already holds it.
- Doing several stages in 1 reply.
- Writing survey items before the research questions and constructs are agreed.
- Treating a search result as a verified source.
- Recording a supervisor decision the student has not reported.

## Limits

- The stage map follows the surveyframe study workflow. A department's own requirements come first.
- The method check gives reasons and options. The choice of method stays with the student and supervisor.
- OpenAlex search needs internet access and either R with the `httr2` package or a chat that can open web pages. Without them the student runs the search or supplies papers, and the gap is recorded. Coverage of a small setting, such as 1 country's airports, may be thin. Report that as a finding.
- Ethics approval, consent wording and data protection stay with the student, the supervisor and the institution.

## Optional read-only review

Ask Codex to review `STUDY_STATUS.md` and the files under `start/`. Tell it: "Review only. Do not edit files. Report findings with file and line references, and distinguish confirmed failures from questions for the student."
