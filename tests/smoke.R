# tests/smoke.R: runs every script of the skill pack on bundled demos and synthetic
# examples, and checks each exit code against the 0, 1, 2 rule.
#
# Test script for this repository. Its made-up records are test fixtures only.
# They are never a model for a study, and an assistant never imitates them.
#
# Usage (from the repo root):
#   Rscript tests/smoke.R [--output DIR] [--html]
#   Rscript tests/smoke.R --help
#
# Runs: --help for every script, the manifest and browser skill checks, the name check,
# the real-data rule check,
# new_study.R on a new and a used folder, a check that the start skill's status
# template matches STUDY_STATUS.md,
# map_columns.R on the 6 synthetic platform exports, run_plan.R, render.R
# (Markdown) and check_numbers.R on 3 demos, and negative controls. --html
# also renders 1 report through Quarto. Uses no network and no account.
# Writes: smoke.tsv (1 row per run) and a log per run to --output, by
# default a temporary folder.
#
# Exit status: 0 every run gave its expected exit code; 1 at least 1 did not
# (see smoke.tsv); 2 could not run.

# Standard preamble: --help prints the header above and exits 0; any error exits 2.
args <- commandArgs(trailingOnly = TRUE)
self_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (any(args %in% c("--help", "-h"))) {
  header <- readLines(self_path, warn = FALSE)
  header <- header[seq_len(which(!startsWith(header, "#"))[1] - 1L)]
  cat(sub("^# ?", "", header), sep = "\n")
  quit(status = 0, save = "no")
}
options(error = function() quit(status = 2, save = "no"))

if (!dir.exists("skills")) stop("Run this from the repo root.", call. = FALSE)
i <- match("--output", args)
out <- if (is.na(i)) tempfile("surveyframe-smoke-", tmpdir = dirname(tempdir())) else args[i + 1L]
dir.create(file.path(out, "logs"), recursive = TRUE, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), "Rscript")

rows <- list()
run <- function(label, expected, script, ...) {
  n <- length(rows) + 1L
  log <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(c(script, ...))),
                                  stdout = TRUE, stderr = TRUE))
  status <- attr(log, "status")
  if (is.null(status)) status <- 0L
  writeLines(log, file.path(out, "logs", sprintf("%02d.log", n)))
  rows[[n]] <<- data.frame(run = n, label = label, expected = expected, exit = status,
                           result = if (identical(as.integer(status), as.integer(expected))) "PASS" else "FAIL")
  invisible(status)
}
o <- function(...) file.path(out, ...)

scripts <- c("scripts/doctor.R", "scripts/build_manifest.R", "scripts/build_function_map.R",
             "scripts/build_browser_skill.R",
             "scripts/search_openalex.R", "scripts/stage_literature.R",
             "skills/surveyframe-analyse/scripts/run_plan.R",
             "skills/surveyframe-bridge/scripts/map_columns.R",
             "skills/surveyframe-bridge/scripts/apply_crosswalk.R",
             "skills/surveyframe-report/scripts/render.R",
             "skills/surveyframe-report/scripts/check_numbers.R",
             "skills/surveyframe-start/scripts/new_study.R",
             "tests/check_names.R", "tests/check_rules.R", "tests/free_workflow.R", "tests/smoke.R",
             "tests/cases/run_cases.R")
for (s in scripts) run(paste("help", s), 0L, s, "--help")

run("manifest check", 0L, "scripts/build_manifest.R", "--check")
run("browser skill check", 0L, "scripts/build_browser_skill.R", "--check")
run("name check", 0L, "tests/check_names.R", "--output", o("names"))
run("real-data rule check", 0L, "tests/check_rules.R")

platforms <- c(qualtrics = "qualtrics", limesurvey = "limesurvey", redcap = "redcap",
               google_forms = "google-forms", surveymonkey = "surveymonkey", kobo = "kobo")
for (p in names(platforms)) {
  run(paste("map_columns", p), 1L, "skills/surveyframe-bridge/scripts/map_columns.R",
      "--input", file.path("tests/fixtures/bridge", paste0(p, "_synthetic.csv")),
      "--platform", platforms[[p]], "--output", o(paste0("crosswalk-", p, ".csv")))
}

for (d in c("likert_scale", "first_survey", "two_group")) {
  ev <- o(paste0("evidence-", d)); rep <- o(paste0("report-", d))
  run(paste("run_plan", d), 0L, "skills/surveyframe-analyse/scripts/run_plan.R",
      "--demo", d, "--output", ev)
  run(paste("render md", d), 0L, "skills/surveyframe-report/scripts/render.R",
      "--evidence", ev, "--output", rep, "--format", "md")
  run(paste("check_numbers", d), 0L, "skills/surveyframe-report/scripts/check_numbers.R",
      "--draft", file.path(rep, "report.md"), "--evidence", ev,
      "--output", file.path(rep, "number-check.tsv"))
}
if ("--html" %in% args) {
  run("render html likert_scale", 0L, "skills/surveyframe-report/scripts/render.R",
      "--evidence", o("evidence-likert_scale"), "--output", o("report-html"), "--format", "html")
}

# Negative controls.
run("run_plan into a used folder", 2L, "skills/surveyframe-analyse/scripts/run_plan.R",
    "--demo", "likert_scale", "--output", o("evidence-likert_scale"))
run("render without evidence", 2L, "skills/surveyframe-report/scripts/render.R",
    "--evidence", o("absent"), "--output", o("report-absent"))
draft <- readLines(o("report-likert_scale", "report.md"))
writeLines(sub("[0-9]+\\.[0-9]+", "9.99", draft), o("altered.md"))
run("check_numbers on an altered draft", 1L, "skills/surveyframe-report/scripts/check_numbers.R",
    "--draft", o("altered.md"), "--evidence", o("evidence-likert_scale"),
    "--output", o("altered.tsv"))
run("map_columns unknown platform", 2L, "skills/surveyframe-bridge/scripts/map_columns.R",
    "--input", "tests/fixtures/bridge/kobo_synthetic.csv",
    "--platform", "unknown", "--output", o("crosswalk-unknown.csv"))
run("new_study creates a study folder", 0L, "skills/surveyframe-start/scripts/new_study.R",
    o("study"), "Synthetic smoke study")
Sys.setenv(COLAB_RELEASE_TAG = "smoke-test")
run("new_study in Colab outside Drive", 2L, "skills/surveyframe-start/scripts/new_study.R",
    o("colab-study"))
run("new_study in Colab with --allow-temporary", 0L, "skills/surveyframe-start/scripts/new_study.R",
    "--allow-temporary", o("colab-temporary"))
Sys.unsetenv("COLAB_RELEASE_TAG")
run("new_study into a used folder", 2L, "skills/surveyframe-start/scripts/new_study.R", o("study"))
same <- identical(readLines("STUDY_STATUS.md", warn = FALSE),
                  readLines("skills/surveyframe-start/references/study-status.md", warn = FALSE))
rows[[length(rows) + 1L]] <- data.frame(run = length(rows) + 1L, label = "study status template copy matches",
                                        expected = 0L, exit = if (same) 0L else 1L,
                                        result = if (same) "PASS" else "FAIL")
run("search_openalex blank query", 2L, "scripts/search_openalex.R", "", o("openalex-blank"))
run("search_openalex unknown option", 2L, "scripts/search_openalex.R", "--sort", "airport", o("openalex-option"))
if (requireNamespace("httr2", quietly = TRUE)) {
  run("search_openalex dry run", 0L, "scripts/search_openalex.R", "--all-access", "--dry-run",
      "airport service quality", o("openalex-dry"))
}
run("stage_literature missing file", 2L, "scripts/stage_literature.R",
    o("absent.tsv"), o("literature"))
run("apply_crosswalk missing inputs", 2L, "skills/surveyframe-bridge/scripts/apply_crosswalk.R",
    o("absent.csv"), o("absent-map.csv"), o("absent.sframe"), o("converted"))

res <- do.call(rbind, rows)
utils::write.table(res, o("smoke.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
cat(sprintf("%d runs: %d PASS, %d FAIL. Results: %s\n", nrow(res), sum(res$result == "PASS"),
            sum(res$result == "FAIL"), o("smoke.tsv")))
if (any(res$result == "FAIL")) {
  print(res[res$result == "FAIL", c("label", "expected", "exit")], row.names = FALSE)
  quit(status = 1, save = "no")
}
quit(status = 0, save = "no")
