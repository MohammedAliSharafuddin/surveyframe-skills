# Free-tier build and test tasks

| Task | Status and acceptance evidence |
|---|---|
| Persist the study handoff | Shared Markdown status template, read-and-update instructions in all four skills, and a synthetic reload. Signed-in browser-to-R handoff remains to be exercised. |
| Start discovery and preserve approved sources | OpenAlex candidate query tested live previously. Local staging validates screening fields, checks PDF signatures, copies approved files and records the shortfall. Licence decisions and downloads remain researcher-reviewed. |
| Design, freeze and prepare optional registration | Synthetic instrument retains authorship and is validated, exported and checked for unchanged inputs. Native optional OSF answers are saved locally. No registration is submitted. |
| Verify free collection and mapping | Synthetic form export and separate marked CSV read-back. Approved rename/drop mapping runs, unresolved mappings stop. The real separate-host and Google Sheet round trip and respondent warning retest remain open. |
| Propagate failures through analysis and reporting | The one-group t-test returns incomplete evidence. The report displays the reason and the checker fails the completeness check. |
| Verify reports and rebuild | Compare two independently rebuilt Markdown reports, check preserved inputs and validate result text. |
| Exercise specialist workflows | All Surveyframe exports remain free. Per-method tests and advanced workflow walkthroughs are separate from the synthetic core acceptance run. |
| Test and publish | Run the synthetic suite and manifest check from the release snapshot. Use [the prompts](TEST_PROMPTS.md) for optional browser tests. |

Run the local acceptance suite from the repository root:

```sh
Rscript --vanilla tests/free_workflow.R
```

The suite uses the bundled demo and generated fixtures. It needs no Google,
OSF, OpenAlex or AI account and makes no external requests.
