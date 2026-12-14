---
name: surveyframe-design
description: Use when someone says "help me design a questionnaire", "turn these objectives into survey items", "adopt the X scale from Y", "check my survey wording" or "I do not code and need to build a survey".
---

# Design a surveyframe questionnaire

## Read first

- Read this whole file before acting, and follow it step by step.
- Real data only. Never simulate, mock or invent responses, datasets, results, papers, OpenAlex records, scales or items.
- With no real responses, stop after the questionnaire and the analysis plan.
- The researcher decides. They mark each paper, approve each draft and choose each option. You suggest, with a 1-line reason.
- In Google Colab, keep the whole study folder in Google Drive and say where it is saved.
- Do 1 step per reply and stop where the skill says.

Use this skill to turn a study objective and supported item wording into a validated surveyframe instrument. Collecting responses and analysis belong to later skills.

If the study folder contains `STUDY_STATUS.md`, read it first. Reuse confirmed decisions and add evidence paths and unresolved issues after the task.

## Real data only

This rule comes before every other instruction in this skill.

- Never generate, simulate, mock or fabricate survey responses, respondents, datasets, results or evidence files, in any language or tool. Never write code that does so, even for a "test", a "demo", an "end-to-end run" or a fallback when a step fails.
- When a study has no real responses yet, stop after the questionnaire and the analysis plan. Say that real responses are needed, and name the next real step: field the survey, then bring back the export.
- Never invent papers, authors, DOIs, OpenAlex IDs, scales or items, including as a fallback when a search fails or is rate limited. Save what the search returned and report the shortfall.
- If the user asks for invented data, decline in 1 sentence and offer the next real step instead.
- Build the instrument only with surveyframe functions or SurveyStudio. Never hand-write HTML, JSON or a plain list that stands in for a `.sframe` file, and never "check" a draft by inventing answers to it. A real pilot with real people is the only response test.

## Match the request

| Request | Do now | Stop when |
|---|---|---|
| "Plan my questionnaire" | Use the two-round design flow: 1 defaulted intake, then 1 complete first draft | Round 2 is validated and the final file path is reported |
| "Turn these articles or scales into items" or "adopt the X scale from Y" | Ask for the source paper or the scale manual when none is supplied. Write no items from memory, even for a well-known scale, and mark the scale `Source incomplete` until the source arrives. To find candidate studies or scales, run the pack's `scripts/search_openalex.R` when R and internet access are available and list only the saved candidates. Name a study from memory only as unverified. Register the supplied sources, use the two-round flow and preserve or clearly mark every item | Round 2 is validated and every item is cited or marked author-written or AI-assisted |
| "Check my questionnaire" | Review wording, construct coverage, measurement evidence and item provenance. Start the two-round drafting flow only if the user asks for revisions | Findings and any missing evidence are recorded |
| "Build the surveyframe file" | Offer SurveyStudio if coding preference is unknown, then use the two-round flow to build items, scales, plan and evidence | A valid `.sframe` file and validation evidence are saved |
| "Test the questionnaire with some data" or "run it end to end" | Apply Real data only. Offer a real pilot with a few real respondents instead | The user has the pilot route. Nothing is generated |
| "I don't code" | Use SurveyStudio as the build route and the two-round flow, following the 0.4.3 screen walk below. Recommend no R file | The downloaded `.sframe` file is moved into the study folder, validated and reported |

## Two-round design flow

### Round 1: 1 intake message

Ask at most 5 questions in 1 message. Every question must include a recommended default. Group related details into 1 question. Cover only what the draft needs: the objective, population and decision, constructs and item sources, response format, analysis plan and preferred build route.

If the user says they do not code, SurveyStudio is the recommended default in the intake. Mention an assistant-built R file only as a second option when this session cannot complete the Studio route. If the user has not said whether they code, offer SurveyStudio before writing R. Recommend SurveyStudio when the session can operate it and download the file. If coding preference is unknown, the user asked you to save the file and this session cannot complete the Studio route, say so in the intake. Offer user-operated SurveyStudio and mark an assistant-built R file as the recommended default, and explain that the user writes and runs no R. Obtain approval for that route through the intake. If an approved route fails, report the blocker and wait for explicit approval before switching routes.

End the Round 1 message with this exact sentence:

`Reply 'ok' to use these defaults.`

Wait for an explicit instruction to proceed. Accept `ok`, or a reply that gives changes and explicitly accepts the defaults for the rest. If the user answers only some questions without authorising the remaining defaults, keep the original intake pending. Silence and unrelated replies do not authorise a draft.

### Complete first draft

After the user explicitly authorises the draft, build the complete first draft in 1 go. End no intermediate work with another question. The first draft must include:

1. The objective map and item-source register.
2. All questionnaire items and response options.
3. The declared scoring scale, with its item IDs, scoring rule, key direction and minimum-answer rule. For a new questionnaire, group compatible items that measure the same construct into a named scale stored in the instrument. A set of response options alone defines no scoring scale.
4. The complete analysis plan, using valid surveyframe method identifiers.
5. The `.sframe` file and saved validation evidence.

Apply the recommended option for every open choice. Label unsourced wording `author-written` or `AI-assisted` as applicable, and never describe it as validated. Check the saved file against the approved design, including the presence and definition of the scoring scale. After validation, list every remaining substantive decision once in 1 numbered list. Mark the recommended option on every number. Repeat no settled choice and spread no decision across several turns. If no decisions remain, ask for `ok` to finalise the draft.

### Round 2: 1 revision and stop

Pair each recommendation with an explicit alternative so a bare number has a clear meaning. Ask the user to reply with only the numbers whose alternatives they want, or `ok` to keep the recommendations. On that reply:

1. Apply only the numbered decisions the user changes.
2. On `ok`, change none of the recommended choices.
3. Revalidate and save the final draft.
4. Raise no new decisions unless validation fails.
5. Send exactly 2 lines in the final reply: `Final draft saved` on the first and the actual `.sframe` file path on the second. End the reply there.

If validation fails, report only the validation failure and the smallest decision required to resolve it. A validation failure reopens no settled design choice.

## Contract

1. Create a study folder. Keep sources, drafts and evidence inside it. Overwrite no existing study.
2. Record the research objective, population, decision, constructs, item sources, response formats and planned analysis in `design/objective-map.md`. Use [references/objective-map.md](references/objective-map.md) and choose only an identifier listed in [references/analysis-methods.md](references/analysis-methods.md).
3. Use the Round 1 answers and stated defaults to complete the objective map. Add no separate approval turn before drafting.
4. For each substantive item, record exact authorised source wording or label it author-written or AI-assisted as applicable. Record version, response anchors, keying and scoring. A paper that names a scale without giving its items or rules is `Source incomplete`. Request the missing source and never substitute items under the published name. Use a clearly identified candidate item pool only when the researcher chooses new development, and record content review, pretesting and evaluation needs. Track measurement readiness separately from structural validation. Use [references/item-sources.md](references/item-sources.md).
5. Check each item and response set against [references/wording-failures.md](references/wording-failures.md). Propose changes to sourced wording and make none silently.
6. Build the instrument with current surveyframe functions such as `sframe_instrument()`, `sframe_item()`, `sframe_scale()`, `sframe_branch()`, `sframe_plan<-` and `sframe_add_references()`.
7. Write a draft with `write_sframe()`. Run `validate_sframe()`, save the validation summary under `evidence/` and inspect `sframe_problems()` and `sframe_notes()`.
8. Present all remaining substantive decisions once after the complete first draft. In Round 2, apply only the numbered changes, write the final draft and validate again.
9. Finish only when the saved validation evidence shows that the final `.sframe` file is valid. End with `Final draft saved` and the actual file path. Start any later bridge or analysis work only on a separate request.

## Optional preregistration

When the researcher is preparing the analysis plan, recommend freezing it before main-study collection or before inspecting existing outcomes where possible. An OSF timestamp makes prior decisions visible and helps separate planned and exploratory analyses. Disclose prior data access and record amendments with reasons. On Report, export the pre-analysis plan and download OSF registration answers under Reproduce and register. In R, use `render_report()` and `sframe_registration_answers(instrument, "osf")`. Let the researcher decide whether to submit. Record the registration URL and date only after confirmation. A local freeze also lets the study proceed. Discuss this while planning, so the final 2-line closeout stays intact.

## SurveyStudio 0.4.3 walk for people who do not code

1. Run `surveyframe::launch_studio(screen = "design")`. Confirm that the SurveyStudio sidebar highlights Design.
2. On Design, open Survey settings. Use General for the questionnaire title and authors. Use Study for the problem statement, objectives (`+ Add objective`, with IDs such as O1), population, sampling method, planned sample size and preregistration fields. Study has no research-question field. Research questions are entered in step 5.
3. Still on Design, use `+ Add question` for questions and structure. Use `Answer options, scales and checks` for reusable choices, scales and attention checks. Keep each item source in the item-source register.
4. Use Edit and Try it on the Design canvas to inspect wording, answer options, mobile layout, required items and branching. A working preview is no validation evidence. Edit and Try it can be hidden in a narrow browser window. Widen the window until they appear.
5. Select Plan in SurveyStudio's left sidebar. Plan is a separate sidebar destination that opens the builder's planning mode. Under Analysis plans, choose `+ Add plan` once for each research question. The form asks for the research question (required), its variables, the analysis method and the decision rule, declared before data collection. In the `.sframe` file each research question is 1 analysis-plan entry. Add only the research questions and analyses approved in the objective map.
6. Select Design again and choose `Save to Studio`. `Save to Studio` hands the survey to the running Studio session by design and writes no file. If the questionnaire was opened from a file and has changed, Studio first asks you to record an amendment or to `Save as a new questionnaire`. The change reaches Studio only after 1 of these. A new survey can also show the message "This instrument was read from '<text>' and its content has changed with no amendment recorded" after `Save to Studio`. The hand-over still works when the status at the bottom of the sidebar reads Valid with the questionnaire version. SurveyStudio 0.4.3 has no Review screen.
7. Select Report in the left sidebar and choose `Download .sframe` at the top of the screen. `Download .sframe` writes the file. The browser saves a `.sframe` file named from the survey title, with spaces and punctuation turned into underscores, usually in the Downloads folder unless the browser is set to ask where. Until surveyframe 0.4.4, do this every time before you close SurveyStudio, because `Save to Studio` never writes your survey to disk. Download again after each `Save to Studio`, because the file holds only what was last handed to Studio. The link appears only while a valid questionnaire is open. If it is missing, fix the problems Design reports first. When the Report screen shows the same "read from '<text>'" message, the download fails and writes no file. Tick `Save as a new questionnaire, without the previous amendment log` first, then download. Chrome may save the file as `download_sframe_btn.html`. Its content is the same `.sframe`, so rename it to end in `.sframe` before moving it.
8. Move the downloaded file into the study folder, for example `instrument/`. Validate the moved copy with `validate_sframe(read_sframe("instrument/<file>.sframe"))` and save that output under `evidence/`. Tell the user a file exists, or name its location, only after it has been downloaded and found on disk.
9. Stop SurveyStudio fully when you finish, after step 7. SurveyStudio 0.4.3 has no stop or quit control, and closing the browser tab leaves it running. Press Ctrl+C in the R console or terminal where `launch_studio()` is running. When Claude started SurveyStudio in the background, it must stop the R process itself along with the shell or `systemd-run` wrapper around it. A background launch can ignore `kill -INT`. On Linux or macOS, find the process that serves the port with `lsof -ti tcp:8765 -sTCP:LISTEN` and stop it with `kill <pid>`. Confirm that the same `lsof` command prints nothing and that `http://127.0.0.1:8765` no longer loads. Start SurveyStudio with a fixed `port`, such as `launch_studio(screen = "design", port = 8765)`, so this check is easy.

## Evidence rule

Only the saved output counts as evidence. State that an instrument is valid, quote an item count or report any statistic only when the value appears in a file under `evidence/`. Record the file name and date in the handover.

## Failure guide

A row marked Anticipated is a likely failure that no surveyframe record documents yet.

| Symptom | Cause | Fix | Source |
|---|---|---|---|
| The assistant builds a mock questionnaire, simulates responses and reports their distribution | The session read no SKILL.md and filled the gap after design with invented data | Apply Real data only: stop after the questionnaire and plan, and ask for real responses | Gemini in Google Colab, 2026-12-14 |
| A scale cannot be scored correctly | A reverse-keyed item was not declared | Confirm the source and key direction, then declare the item as reversed in the scale | Anticipated |
| Validation reports unknown item IDs | A scale, branch or plan refers to an item ID that is absent or misspelt | Use 1 stable ID per item and update the reference after user approval | `validate_sframe()` reference checks, see `?validate_sframe` |
| A Likert item arrives as free text | The item type or coded choice set does not match the intended response format | Define an ordered choice set with explicit stored values and labels | Anticipated |
| Missing answers look like a real category | A sentinel such as `99` was included as an ordinary response | Use missing values for non-response and keep any special code documented outside the valid scale | surveyframe 0.4.3 NEWS: a scored `99` code dropped alpha from .78 to .04 |
| A well-known scale is written out from memory as an adaptation | The request named a scale and its paper but supplied neither | Ask for the source and mark the scale `Source incomplete`. Write no items until it arrives | Browser skill test in Claude, 2026-12-10: 22 SERVQUAL items written from memory |
| A respondent can reach an impossible page | A branch targets a missing item or uses values that differ from the stored codes | Check the target ID and branch condition against the choice set, then revalidate | surveyframe 0.4.2 NEWS: a multi-select stored as 1 value failed a branch rule. `validate_sframe()` branch target checks |

## Boundary

- A design uses exactly 2 user decision rounds. Turn no open choice into a new question.
- Ask no more than 5 Round 1 questions, state a default for each and never treat silence as approval.
- After Round 1, build and validate the complete first draft before asking for changes.
- Present every remaining decision once, numbered, with its recommended option marked.
- Round 2 changes only the numbers the user names. `ok` accepts the recommendations unchanged.
- After successful Round 2 validation, raise no new decisions and stop with `Final draft saved` plus the file path.
- If coding preference is unknown, offer SurveyStudio before writing R.

## Not for

- Bringing Qualtrics, LimeSurvey, REDCap, Google Forms, SurveyMonkey or Kobo exports into a study. Use `surveyframe-bridge`.
- Analysing responses. Use `surveyframe-analyse`.
- Writing an APA 7 report. Use `surveyframe-report`.

## Common mistakes

- Starting with item wording before the objective, construct and decision are agreed.
- Treating a convenient item as a validated measure.
- Rewording a published scale without recording the change.
- Using labels in some places and stored codes in others.
- Calling the declared analysis plan a pre-registration.
- Treating a preview that looks correct as validation evidence.

## Limits

- SurveyStudio and surveyframe validate structure. Content validity and permission to reuse a scale need separate evidence.
- A preview or invented answers validate no instrument. Only a real pilot and real responses test it.
- Translation, cultural adaptation, accessibility and mode effects need qualified review with the target population.
- The researcher remains responsible for ethics approval, consent wording, sampling and data protection.

## Optional read-only review

Ask Codex to review the objective map, item-source register, wording audit and saved validation evidence. Tell it: "Review only. Do not edit files. Report findings with file and line references, and distinguish confirmed failures from questions for the researcher."
