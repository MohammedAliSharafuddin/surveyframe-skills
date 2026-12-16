# Stage map

The 12 stages of a survey study in the surveyframe workflow. Show this map with the student's current stage marked `<- you are here`. Keep it short in chat: the stage number, its plain name and the skill.

| Stage | Plain name | You are here if you have | Done when you have | Skill |
|---|---|---|---|---|
| 1 | Open the study and search | A general question or a set of papers | A first search log, or a register of the papers you brought | `surveyframe-start` |
| 2 | Choose your sources | A search log | A list of sources you have read and approved | `surveyframe-start` |
| 3 | Find the gap and the questions | Approved sources | A problem statement, research questions, a method check and constructs | `surveyframe-start` |
| 4 | Ethics and data handling | Research questions and a method | Your institution's ethics decision and a consent plan | `surveyframe-start` records it. The institution decides |
| 5 | Choose or build measures | Constructs | Each construct matched to a published scale or a new candidate item pool | `surveyframe-design` |
| 6 | Draft the questionnaire and the analysis plan | Measures | A validated `.sframe` file and a declared analysis plan | `surveyframe-design` |
| 7 | Test delivery and pilot | A validated `.sframe` file | A test response read back and pilot changes recorded | `surveyframe-bridge` for the read-back |
| 8 | Freeze the plan | A piloted instrument | A frozen instrument and plan, with optional OSF registration | `surveyframe-design` |
| 9 | Open collection | A frozen instrument and ethics approval | A live survey on your platform | Your survey platform |
| 10 | Close and import | Responses on a platform | Checked responses and an approved crosswalk | `surveyframe-bridge` |
| 11 | Run the declared analysis | Checked responses | Saved results under `evidence/` | `surveyframe-analyse` |
| 12 | Report and archive | Saved results | A report whose numbers match the evidence | `surveyframe-report` |

## Supervisor checkpoints

Mark these in the study status as pending until the student reports the decision: research questions (stage 3), method (stage 3), ethics (stage 4), scale choice (stage 5) and final instrument (stage 8).

The next action is always the first pending stage or checkpoint in this order. Ethics (stage 4) comes before a pilot with participants (stage 7) and before collection opens (stage 9). While ethics is pending, never name fielding, piloting with people or collection as the next action.

## Example map in chat

For a student with a general question and nothing else:

```
1 Open the study and search      <- you are here
2 Choose your sources
3 Find the gap and the questions
4 Ethics and data handling
5 to 12 Measures, questionnaire, pilot, collection, analysis and report
```
