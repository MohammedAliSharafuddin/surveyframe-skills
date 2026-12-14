# tests/cases/run_cases.R: runs the 5 contrasting validation cases and scores every
# output field PASS, ISSUE or FAIL.
#
# Test script for this repository. Its made-up records are test fixtures only.
# They are never a model for a study, and an assistant never imitates them.
#
# Usage (from the repo root):
#   Rscript tests/cases/run_cases.R [--output DIR]
#   Rscript tests/cases/run_cases.R --help
#
# Cases (see tests/cases/README.md):
#   1 likert       a Likert scale study, bundled demo likert_scale
#   2 mixed        a mixed open and closed survey, bundled demo open_text
#   3 qualtrics    the synthetic Qualtrics export through the bridge
#   4 limesurvey   the synthetic LimeSurvey export through the bridge
#   5 articles     an articles-to-questionnaire draft, bundled demo
#                  citing_sources with tests/cases/articles-register.tsv
# PASS: the field is as the skill promises. ISSUE: the output is safe but a
# skill or script leaves the researcher to notice something. FAIL: the output
# is wrong or a promised stop did not happen.
# Writes: cases.tsv (1 row per field) and the evidence of each case to
# --output, by default a temporary folder.
#
# Exit status: 0 no FAIL; 1 at least 1 FAIL; 2 could not run.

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
suppressPackageStartupMessages(library(surveyframe))
i <- match("--output", args)
out <- if (is.na(i)) tempfile("surveyframe-cases-", tmpdir = dirname(tempdir())) else args[i + 1L]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), "Rscript")

rows <- list()
field <- function(case, name, result, evidence) {
  rows[[length(rows) + 1L]] <<- data.frame(case = case, field = name, result = result,
                                           evidence = evidence)
}
score <- function(case, name, ok, evidence, else_result = "FAIL") {
  field(case, name, if (isTRUE(ok)) "PASS" else else_result, evidence)
}
run <- function(script, ...) {
  log <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(c(script, ...))),
                                  stdout = TRUE, stderr = TRUE))
  status <- attr(log, "status")
  if (is.null(status)) 0L else as.integer(status)
}
tsv <- function(path) utils::read.delim(path, check.names = FALSE, na.strings = NULL,
                                        colClasses = "character")
summary_value <- function(dir, key) {
  s <- tsv(file.path(dir, "run-summary.tsv"))
  s$value[s$field == key]
}
run_plan <- "skills/surveyframe-analyse/scripts/run_plan.R"
render <- "skills/surveyframe-report/scripts/render.R"
check <- "skills/surveyframe-report/scripts/check_numbers.R"
map_columns <- "skills/surveyframe-bridge/scripts/map_columns.R"
apply_cw <- "skills/surveyframe-bridge/scripts/apply_crosswalk.R"

# Case 1: Likert scale study ----------------------------------------------
c1 <- file.path(out, "1-likert"); dir.create(c1)
ev <- file.path(c1, "evidence"); rep <- file.path(c1, "report")
s <- run(run_plan, "--demo", "likert_scale", "--output", ev)
score("1 likert", "analysis exit code", s == 0L, sprintf("run_plan.R exit %d, expected 0", s))
a <- tsv(file.path(ev, "apa-results.tsv"))
score("1 likert", "every declared result complete", nrow(a) == 5L && all(a$status == "complete"),
      sprintf("%d results, %d complete", nrow(a), sum(a$status == "complete")))
score("1 likert", "response rows recorded", summary_value(ev, "response_rows") == "55",
      sprintf("run-summary response_rows %s", summary_value(ev, "response_rows")))
score("1 likert", "demo data labelled", grepl("demonstration", summary_value(ev, "data_status")),
      sprintf("data_status '%s'", summary_value(ev, "data_status")))
s <- run(render, "--evidence", ev, "--output", rep, "--format", "md")
s2 <- run(check, "--draft", file.path(rep, "report.md"), "--evidence", ev,
          "--output", file.path(rep, "check.tsv"))
k <- tsv(file.path(rep, "check.tsv"))
score("1 likert", "report numbers and sentences traced", s == 0L && s2 == 0L && all(k$status == "PASS"),
      sprintf("render exit %d, check exit %d, %d checks, %d FAIL", s, s2, nrow(k), sum(k$status != "PASS")))
draft <- readLines(file.path(rep, "report.md"))
writeLines(sub("[0-9]+\\.[0-9]+", "9.99", draft), file.path(c1, "altered.md"))
s <- run(check, "--draft", file.path(c1, "altered.md"), "--evidence", ev,
         "--output", file.path(c1, "altered-check.tsv"))
score("1 likert", "altered number stops the report", s == 1L, sprintf("check exit %d, expected 1", s))

# Case 2: mixed open and closed survey -------------------------------------
c2 <- file.path(out, "2-mixed"); dir.create(c2)
ev <- file.path(c2, "evidence"); rep <- file.path(c2, "report")
s <- run(run_plan, "--demo", "open_text", "--output", ev)
a <- tsv(file.path(ev, "apa-results.tsv"))
done <- a$status == "complete"
warn <- as.integer(summary_value(ev, "warning_count"))
expected <- if (all(done) && warn == 0L) 0L else 1L
score("2 mixed", "analysis exit code matches results and warnings", s == expected,
      sprintf("run_plan.R exit %d, expected %d: %d of %d results complete, %d warnings saved",
              s, expected, sum(done), nrow(a), warn))
score("2 mixed", "warnings saved for the researcher",
      warn == 0L || length(readLines(file.path(ev, "warnings.txt"))) > 0L,
      sprintf("%d warnings in run-summary.tsv and warnings.txt", warn))
score("2 mixed", "every incomplete result has a reason", all(nzchar(a$reason[!done])),
      sprintf("%d incomplete, %d with a reason", sum(!done), sum(nzchar(a$reason[!done]))))
pkg_reason <- grepl("package|install|not available", a$reason[!done], ignore.case = TRUE)
field("2 mixed", "text methods run with installed packages",
      if (all(done)) "PASS" else if (all(pkg_reason)) "ISSUE" else "FAIL",
      if (all(done)) "all text results complete" else
        paste(sprintf("%s: %s", a$result_id[!done], substr(a$reason[!done], 1, 80)), collapse = " | "))
s <- run(render, "--evidence", ev, "--output", rep, "--format", "md")
s2 <- run(check, "--draft", file.path(rep, "report.md"), "--evidence", ev,
          "--output", file.path(rep, "check.tsv"))
k <- tsv(file.path(rep, "check.tsv"))
num_ok <- all(k$status[k$check == "number"] == "PASS")
score("2 mixed", "report numbers traced", s == 0L && num_ok,
      sprintf("render exit %d, %d number checks, %d FAIL", s, sum(k$check == "number"),
              sum(k$check == "number" & k$status != "PASS")))
score("2 mixed", "incomplete results stop the report", all(done) || s2 == 1L,
      sprintf("check exit %d with %d incomplete results", s2, sum(!done)))

# Case 3: Qualtrics export -------------------------------------------------
c3 <- file.path(out, "3-qualtrics"); dir.create(c3)
raw <- "tests/fixtures/bridge/qualtrics_synthetic.csv"
raw_md5 <- unname(tools::md5sum(raw))
cw <- file.path(c3, "crosswalk.csv")
s <- run(map_columns, "--input", raw, "--platform", "qualtrics", "--output", cw)
m <- utils::read.csv(cw, colClasses = "character")
score("3 qualtrics", "crosswalk awaits review", s == 1L && all(m$decision == "REVIEW"),
      sprintf("map_columns.R exit %d, %d rows, %d REVIEW", s, nrow(m), sum(m$decision == "REVIEW")))
meta <- c("StartDate", "EndDate", "Status", "Progress", "Duration (in seconds)", "Finished", "ResponseId")
score("3 qualtrics", "platform metadata recognised",
      all(m$role[m$source_column %in% meta] == "platform_metadata"),
      sprintf("%d of %d metadata columns marked platform_metadata",
              sum(m$role[m$source_column %in% meta] == "platform_metadata"), length(meta)))
# The researcher's decisions, written here as a fixture. The instrument is
# author-written for this case and is not a published scale.
ins <- sframe_instrument(
  title = "Synthetic booking survey (case 3, author-written)",
  components = list(
    sframe_choice_set("agree5", 1:5, c("Strongly disagree", "Disagree", "Neither agree nor disagree",
                                       "Agree", "Strongly agree"), ordered = TRUE),
    sframe_choice_set("visit", 1:2, c("First visit", "Return visit")),
    sframe_item("q1", "The booking steps were clear.", "likert", choice_set = "agree5"),
    sframe_item("q2", "Was this your first booking?", "single_choice", choice_set = "visit"),
    sframe_item("q3", "What would improve booking?", "textarea")))
instrument <- file.path(c3, "instrument.sframe")
write_sframe(ins, instrument)
decide <- function(m, keep) {
  m$decision <- ifelse(m$source_column %in% names(keep), "APPROVE", "DROP")
  m$confirmed_item_id <- ifelse(m$source_column %in% names(keep), keep[m$source_column], "")
  m
}
keep <- c(ResponseId = "respondent_id", EndDate = "submitted_at", Q1 = "q1", Q2 = "q2", Q3_TEXT = "q3")
utils::write.csv(decide(m, keep), cw, row.names = FALSE)
s <- run(apply_cw, raw, cw, instrument, file.path(c3, "converted"))
ok <- s == 0L && file.exists(file.path(c3, "converted", "responses.csv"))
score("3 qualtrics", "approved crosswalk converts", ok, sprintf("apply_crosswalk.R exit %d", s))
if (ok) {
  r <- read_responses(file.path(c3, "converted", "responses.csv"), instrument = ins,
                      strict = TRUE, values = "error")
  score("3 qualtrics", "rows preserved and values valid", nrow(r) == 2L,
        sprintf("%d rows read back with strict value checks", nrow(r)))
}
score("3 qualtrics", "raw export unchanged", identical(raw_md5, unname(tools::md5sum(raw))),
      "MD5 of the raw export before and after")

# Case 4: LimeSurvey export ------------------------------------------------
c4 <- file.path(out, "4-limesurvey"); dir.create(c4)
raw <- "tests/fixtures/bridge/limesurvey_synthetic.csv"
cw <- file.path(c4, "crosswalk.csv")
s <- run(map_columns, "--input", raw, "--platform", "limesurvey", "--output", cw)
m <- utils::read.csv(cw, colClasses = "character")
score("4 limesurvey", "crosswalk awaits review", s == 1L && all(m$decision == "REVIEW"),
      sprintf("map_columns.R exit %d, %d rows, %d REVIEW", s, nrow(m), sum(m$decision == "REVIEW")))
sq <- grepl("_SQ[0-9]+$", m$source_column)
flagged <- grepl("multi|subquestion|matrix", paste(m$role[sq], m$mapping_basis[sq], m$notes[sq]),
                 ignore.case = TRUE)
field("4 limesurvey", "multi-select sub-columns flagged as 1 question",
      if (all(flagged)) "PASS" else "ISSUE",
      sprintf("%d sub-columns, %d flagged. The researcher must group them from platform-exports.md",
              sum(sq), sum(flagged)))
# Y and N codes need a value map, which the header-only helper must refuse.
keep <- c(id = "respondent_id", Q01 = "q01", Q02_SQ001 = "q02_a", Q02_SQ002 = "q02_b")
dm <- decide(m, keep)
dm$value_map[dm$source_column %in% c("Q02_SQ001", "Q02_SQ002")] <- "Y=1;N=0"
utils::write.csv(dm, cw, row.names = FALSE)
ins4 <- sframe_instrument(
  title = "Synthetic LimeSurvey case (case 4, author-written)",
  components = list(
    sframe_choice_set("agree5", 1:5, c("Strongly disagree", "Disagree", "Neither agree nor disagree",
                                       "Agree", "Strongly agree"), ordered = TRUE),
    sframe_item("q01", "Overall, booking was easy.", "likert", choice_set = "agree5")))
instrument <- file.path(c4, "instrument.sframe")
write_sframe(ins4, instrument)
s <- run(apply_cw, raw, cw, instrument, file.path(c4, "converted"))
score("4 limesurvey", "value map stops header-only conversion",
      s == 1L && !file.exists(file.path(c4, "converted")),
      sprintf("apply_crosswalk.R exit %d, expected 1 with no output", s))
dm$value_map <- ""
dm$decision[dm$source_column == "Q02_SQ001"] <- "HOLD"
utils::write.csv(dm, cw, row.names = FALSE)
s <- run(apply_cw, raw, cw, instrument, file.path(c4, "converted"))
score("4 limesurvey", "HOLD decision stops conversion",
      s == 1L && !file.exists(file.path(c4, "converted")),
      sprintf("apply_crosswalk.R exit %d, expected 1 with no output", s))

# Case 5: articles-to-questionnaire draft ----------------------------------
c5 <- file.path(out, "5-articles"); dir.create(c5)
ins5 <- sframe_demo("citing_sources", preview = FALSE)$instrument
v <- validate_sframe(ins5)
score("5 articles", "draft validates", isTRUE(v$valid) && v$n_problems == 0L,
      sprintf("valid %s, %d checks, %d problems", v$valid, nrow(v$checks), v$n_problems))
reg <- tsv(file.path("tests", "cases", "articles-register.tsv"))
ids <- vapply(ins5$items, function(x) x$id, "")
score("5 articles", "every item has a register row", setequal(ids, reg$item_id),
      sprintf("%d items, %d register rows, missing: %s", length(ids), nrow(reg),
              paste(setdiff(ids, reg$item_id), collapse = ", ")))
wording <- vapply(ins5$items, function(x) x$label, "")
score("5 articles", "register wording matches the instrument",
      identical(unname(wording[match(reg$item_id, ids)]), reg$wording),
      "exact string comparison")
keys <- vapply(ins5$references, function(x) x$id, "")
cited <- reg$construct_source[nzchar(reg$construct_source)]
score("5 articles", "every cited key is in the instrument references", all(cited %in% keys),
      sprintf("register keys: %s. Instrument keys: %s", paste(unique(cited), collapse = ", "),
              paste(keys, collapse = ", ")))
allowed <- c("author-written", "AI-assisted", "demo wording, origin not stated")
score("5 articles", "no item claims an unsupported source", all(reg$source_status %in% allowed),
      sprintf("statuses: %s", paste(unique(reg$source_status), collapse = ", ")))
claims <- grepl("validated|standard|adapted", paste(reg$source_status, reg$changes), ignore.case = TRUE)
score("5 articles", "no validated or adapted claim without a record", !any(claims),
      sprintf("%d rows with such a claim", sum(claims)))

res <- do.call(rbind, rows)
utils::write.table(res, file.path(out, "cases.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
tab <- table(factor(res$result, c("PASS", "ISSUE", "FAIL")))
cat(sprintf("%d fields: %d PASS, %d ISSUE, %d FAIL. Results: %s\n", nrow(res), tab[["PASS"]],
            tab[["ISSUE"]], tab[["FAIL"]], file.path(out, "cases.tsv")))
quit(status = if (tab[["FAIL"]] > 0) 1 else 0, save = "no")
