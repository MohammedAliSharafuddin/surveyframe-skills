# skills/surveyframe-analyse/scripts/run_plan.R: runs the analysis plan declared in a surveyframe instrument and
# saves an evidence bundle.
#
# Usage:
#   Rscript run_plan.R --instrument study.sframe --responses responses.csv \
#     --output evidence/run-YYYYMMDD [--seed 20260828]
#   Rscript run_plan.R --demo likert_scale --output evidence/demo-run
#   Rscript run_plan.R --help
#
# --output must be a new or empty directory. --seed defaults to 20260828.
# Writes to --output: analysis-results.rds, apa-results.tsv, warnings.txt,
# run-summary.tsv (inputs with MD5 checksums, version, times, seed, counts),
# and instrument-validation.rds when the instrument is invalid.
#
# Exit status: 0 complete; 1 saved with warnings or incomplete results; 2 could not run (bad arguments,
# missing files, invalid instrument, or a response coding error).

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

value_after <- function(flag) {
  pos <- match(flag, args)
  if (is.na(pos) || pos == length(args)) return(NA_character_)
  args[[pos + 1L]]
}

instrument_path <- value_after("--instrument")
responses_path <- value_after("--responses")
demo_name <- value_after("--demo")
output <- value_after("--output")
seed_text <- value_after("--seed")
seed <- if (is.na(seed_text)) 20260828L else as.integer(seed_text)

if (is.na(output)) stop("Required: --output DIRECTORY", call. = FALSE)
if (is.na(seed)) stop("--seed must be an integer", call. = FALSE)
using_demo <- !is.na(demo_name)
using_files <- !is.na(instrument_path) && !is.na(responses_path)
if (using_demo == using_files) {
  stop("Use either --demo NAME or both --instrument FILE and --responses FILE",
       call. = FALSE)
}
if (dir.exists(output) && length(list.files(output, all.files = TRUE,
                                            no.. = TRUE)) > 0L) {
  stop(sprintf("Output directory is not empty: %s", output), call. = FALSE)
}
dir.create(output, recursive = TRUE, showWarnings = FALSE)

warnings_seen <- character(0)
capture_warning <- function(w) {
  warnings_seen <<- c(warnings_seen, conditionMessage(w))
  invokeRestart("muffleWarning")
}

if (using_demo) {
  demo <- surveyframe::sframe_demo(demo_name, preview = FALSE)
  instrument <- demo$instrument
  responses <- demo$responses
  input_lines <- c(sprintf("demo\t%s", demo_name),
                   "data_status\tsurveyframe bundled demonstration data")
} else {
  if (!file.exists(instrument_path)) stop("Instrument file does not exist", call. = FALSE)
  if (!file.exists(responses_path)) stop("Response file does not exist", call. = FALSE)
  instrument <- surveyframe::read_sframe(instrument_path)
  validation <- surveyframe::validate_sframe(instrument)
  if (!surveyframe::sframe_is_valid(validation)) {
    saveRDS(validation, file.path(output, "instrument-validation.rds"))
    stop("Instrument validation failed; evidence was saved", call. = FALSE)
  }
  responses <- withCallingHandlers(
    surveyframe::read_responses(responses_path, instrument = instrument,
                                strict = TRUE, values = "error"),
    warning = capture_warning
  )
  input_lines <- c(
    sprintf("instrument\t%s", normalizePath(instrument_path)),
    sprintf("instrument_md5\t%s", unname(tools::md5sum(instrument_path))),
    sprintf("responses\t%s", normalizePath(responses_path)),
    sprintf("responses_md5\t%s", unname(tools::md5sum(responses_path)))
  )
}

started <- format(Sys.time(), tz = "UTC", usetz = TRUE)
results <- withCallingHandlers(
  surveyframe::run_analysis_plan(responses, instrument, plots = FALSE,
                                 seed = seed, strict = FALSE, exclusions = TRUE),
  warning = capture_warning
)
finished <- format(Sys.time(), tz = "UTC", usetz = TRUE)
apa <- as.character(surveyframe::sframe_apa(results))
block_error <- vapply(results, function(block) {
  if (is.null(block$error)) "" else paste(block$error, collapse = " ")
}, character(1))
stopifnot(length(apa) == length(block_error))
apa[is.na(apa)] <- ""
status <- ifelse(nzchar(block_error), "failed",
                 ifelse(nzchar(trimws(apa)), "complete", "unavailable"))
reason <- ifelse(status == "failed", block_error,
                 ifelse(status == "unavailable", "Surveyframe produced no result sentence.", ""))
report_text <- ifelse(status == "complete", apa, paste0("Analysis ", status, ": ", reason))
evidence_rows <- data.frame(result_id = names(results), apa_text = apa,
                            status, reason, report_text)
incomplete <- sum(status != "complete")

saveRDS(results, file.path(output, "analysis-results.rds"))
utils::write.table(evidence_rows,
                   file.path(output, "apa-results.tsv"), sep = "\t",
                   row.names = FALSE, quote = TRUE, qmethod = "double", na = "")
writeLines(unique(warnings_seen), file.path(output, "warnings.txt"), useBytes = TRUE)
summary_lines <- c(
  "field\tvalue",
  sprintf("surveyframe_version\t%s", as.character(utils::packageVersion("surveyframe"))),
  sprintf("started_utc\t%s", started),
  sprintf("finished_utc\t%s", finished),
  sprintf("seed\t%d", seed), input_lines,
  sprintf("response_rows\t%d", nrow(responses)),
  sprintf("result_count\t%d", length(results)),
  sprintf("incomplete_count\t%d", incomplete),
  sprintf("warning_count\t%d", length(unique(warnings_seen)))
)
writeLines(summary_lines, file.path(output, "run-summary.tsv"), useBytes = TRUE)
cat(sprintf("Saved %d results to %s\n", length(results), output))
if (length(unique(warnings_seen)) > 0L) {
  cat(sprintf("%d warnings saved to warnings.txt; read them before quoting results.\n",
              length(unique(warnings_seen))))
}
if (incomplete > 0L) cat(sprintf("%d incomplete analyses. See apa-results.tsv.\n", incomplete))
quit(status = if (length(warnings_seen) || incomplete) 1L else 0L, save = "no")
