# tests/free_workflow.R: runs the synthetic free study workflow end to end, from a
# frozen instrument through mapping, analysis and report to a failed-result
# regression. It uses bundled demo data and generated fixtures, and no online
# service or account.
#
# Test script for this repository. Its made-up records are test fixtures only.
# They are never a model for a study, and an assistant never imitates them.
#
# Usage (from the repo root):
#   Rscript --vanilla tests/free_workflow.R          run, then delete the output
#   Rscript --vanilla tests/free_workflow.R --keep   run and keep the output
#   Rscript --vanilla tests/free_workflow.R --help
#
# Writes: a temporary folder, deleted after a pass unless --keep is given.
#
# Exit status: 0 every step passed; 2 a step failed or could not run.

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

stopifnot(requireNamespace("surveyframe", quietly = TRUE))
out <- tempfile("surveyframe-free-", tmpdir = if ("--keep" %in% args) dirname(tempdir()) else tempdir())
dir.create(out)
cat("Synthetic evidence:", out, "\n")

run <- function(script, args, expected = 0L) {
  log <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                 c("--vanilla", shQuote(c(script, args))), stdout = TRUE, stderr = TRUE))
  status <- attr(log, "status")
  if (is.null(status)) status <- 0L
  if (!identical(status, expected)) {
    stop(script, " exited ", status, ", expected ", expected, "\n",
         paste(log, collapse = "\n"), call. = FALSE)
  }
  invisible(log)
}
read_tsv <- function(path) utils::read.delim(path, check.names = FALSE, na.strings = NULL)
check_manifest <- function() run("scripts/build_manifest.R", "--check")

demo <- surveyframe::sframe_demo("likert_scale", preview = FALSE)
study <- demo$instrument
study$meta$title <- "Synthetic free-tier acceptance study"
study$meta$authors <- list(surveyframe::sframe_author("Synthetic Researcher",
                                                     affiliation = "Demonstration only"))
instrument <- file.path(out, "study.sframe")
surveyframe::write_sframe(study, instrument, new_instrument = TRUE)
frozen <- surveyframe::read_sframe(instrument)
stopifnot(surveyframe::sframe_is_valid(surveyframe::validate_sframe(frozen)),
          frozen$meta$authors[[1L]]$name == "Synthetic Researcher")
initial_hash <- tools::md5sum(instrument)

# Local form export and CSV read-back stand in for external collection.
surveyframe::export_survey(frozen, file.path(out, "survey.html"), open = FALSE)
stopifnot(file.info(file.path(out, "survey.html"))$size > 0L)
raw <- file.path(out, "raw.csv")
vendor <- utils::read.csv(demo$responses_path, colClasses = "character",
                          check.names = FALSE, na.strings = NULL)
targets <- names(vendor)
names(vendor)[names(vendor) == "org_1"] <- "Vendor Item 1"
utils::write.csv(vendor, raw, row.names = FALSE)
raw_hash <- tools::md5sum(raw)
approval <- data.frame(source_column = names(vendor), confirmed_item_id = targets,
                       decision = "APPROVE", value_map = "")
mapping <- file.path(out, "crosswalk.csv")
pending <- approval
pending$decision[[1L]] <- "HOLD"
utils::write.csv(pending, mapping, row.names = FALSE)
bridge <- "skills/surveyframe-bridge/scripts/apply_crosswalk.R"
conversion <- file.path(out, "converted")
run(bridge, c(raw, mapping, instrument, conversion), 1L)
stopifnot(!file.exists(conversion))
utils::write.csv(approval, mapping, row.names = FALSE)
run(bridge, c(raw, mapping, instrument, conversion))
responses <- file.path(conversion, "responses.csv")
parsed <- surveyframe::read_responses(responses, instrument = frozen, strict = TRUE, values = "error")
stopifnot(nrow(parsed) == nrow(demo$responses),
          identical(as.character(parsed$respondent_id), as.character(demo$responses$respondent_id)))
pilot <- parsed[1L, , drop = FALSE]
stopifnot(nrow(pilot) == 1L, !anyNA(pilot$respondent_id))
pilot$respondent_id <- paste0("pilot-", pilot$respondent_id)
pilot_file <- file.path(out, "pilot-readback.csv")
utils::write.csv(pilot, pilot_file, row.names = FALSE)
pilot_saved <- surveyframe::read_responses(pilot_file, instrument = frozen, strict = TRUE,
                                           values = "error")
stopifnot(identical(pilot$respondent_id, pilot_saved$respondent_id),
          !pilot_saved$respondent_id %in% parsed$respondent_id)

answers <- file.path(out, "osf-answers.md")
surveyframe::sframe_registration_answers(frozen, "osf", output_file = answers, format = "md")
stopifnot(file.info(answers)$size > 0L)
# The PDF and licence are explicitly synthetic fixtures, not literature claims.
pdf_path <- file.path(out, "synthetic-source.pdf")
grDevices::pdf(pdf_path)
graphics::plot.new()
graphics::text(0.5, 0.5, "Synthetic source fixture")
invisible(grDevices::dev.off())
screening <- data.frame(id = "fixture", decision = "INCLUDE", licence = "cc0",
                        version = "synthetic", source_url = "https://example.org/fixture",
                        licence_evidence = "Synthetic acceptance fixture",
                        pdf_path = "synthetic-source.pdf")
screening_file <- file.path(out, "screening.tsv")
utils::write.table(screening, screening_file, sep = "\t", row.names = FALSE)
library_dir <- file.path(out, "literature")
run("scripts/stage_literature.R", c(screening_file, library_dir))
writeLines("A text file", file.path(out, "not-a-pdf.txt"))
screening$pdf_path <- "not-a-pdf.txt"
invalid_pdf <- file.path(out, "invalid-pdf.tsv")
utils::write.table(screening, invalid_pdf, sep = "\t", row.names = FALSE)
invalid_library <- file.path(out, "invalid-literature")
run("scripts/stage_literature.R", c(invalid_pdf, invalid_library), 2L)
stopifnot(!file.exists(invalid_library))
stopifnot(read_tsv(file.path(library_dir, "summary.tsv"))$shortfall == 49L,
          identical(unname(tools::md5sum(pdf_path)),
                    unname(tools::md5sum(file.path(library_dir, "pdfs", "fixture.pdf")))))
status <- readLines("STUDY_STATUS.md")
fields <- c("Confirmed author names in order" = "- Authors: Synthetic Researcher",
            "Approved literature register" = "- Sources: literature/screening.tsv",
            "Instrument path" = "- Instrument: study.sframe",
            "Analysis plan" = "- OSF: prepared locally, unsubmitted")
for (field in names(fields)) status[startsWith(status, paste0("- ", field))] <- fields[[field]]
writeLines(status, file.path(out, "study-status.md"))
resume <- readLines(file.path(out, "study-status.md"))
stopifnot(any(grepl("Synthetic Researcher", resume, fixed = TRUE)),
          file.exists(file.path(out, sub("^- Instrument: ", "", grep("^- Instrument:", resume, value = TRUE)))))
run_plan <- "skills/surveyframe-analyse/scripts/run_plan.R"
render <- "skills/surveyframe-report/scripts/render.R"
check <- "skills/surveyframe-report/scripts/check_numbers.R"
analyse <- function(instrument, responses, evidence, expected = 0L) {
  run(run_plan, c("--instrument", instrument, "--responses", responses, "--output", evidence),
      expected)
}
report <- function(evidence, target, expected = 0L) {
  run(render, c("--evidence", evidence, "--output", target, "--format", "md"))
  run(check, c("--draft", file.path(target, "report.md"), "--evidence", evidence,
               "--output", file.path(target, "verification.tsv")), expected)
}

evidence <- file.path(out, "evidence")
analyse(instrument, responses, evidence)
report(evidence, file.path(out, "report"))
codebook <- surveyframe::sframe_codebook(frozen, format = "md")
stopifnot(any(grepl("org_1", codebook$markdown, fixed = TRUE)))
writeLines(codebook$markdown, file.path(out, "codebook.md"))
notebook <- surveyframe::sframe_analysis_qmd(frozen, parsed, dir = file.path(out, "notebook"),
                                           basename = "study")
stopifnot(length(list.files(file.path(out, "notebook"))) >= 4L)
rows <- read_tsv(file.path(evidence, "apa-results.tsv"))
stopifnot(nrow(rows) == 5L, all(rows$status == "complete"))
analyse(instrument, responses, file.path(out, "rebuild"))
report(file.path(out, "rebuild"), file.path(out, "rebuilt-report"))
stopifnot(identical(readLines(file.path(out, "report", "report.md")),
                    readLines(file.path(out, "rebuilt-report", "report.md"))),
          identical(raw_hash, tools::md5sum(raw)), identical(initial_hash, tools::md5sum(instrument)))

bad <- surveyframe::sframe_demo("first_survey", preview = FALSE)
bad_instrument <- file.path(out, "single-group.sframe")
bad_responses <- file.path(out, "single-group.csv")
surveyframe::write_sframe(bad$instrument, bad_instrument)
raw_bad <- utils::read.csv(bad$responses_path, check.names = FALSE)
raw_bad$age[raw_bad$age > 100] <- NA
raw_bad$attendee_type[] <- raw_bad$attendee_type[[1L]]
utils::write.csv(raw_bad, bad_responses, row.names = FALSE)
failed <- file.path(out, "failed-evidence")
analyse(bad_instrument, bad_responses, failed, 1L)
failed_report <- file.path(out, "failed-report")
report(failed, failed_report, 1L)
failed_rows <- read_tsv(file.path(failed, "apa-results.tsv"))
failed_checks <- read_tsv(file.path(failed_report, "verification.tsv"))
stopifnot(identical(failed_rows$result_id[failed_rows$status == "failed"], "RQ3"),
          any(grepl("requires exactly two groups", readLines(file.path(failed_report, "report.md")),
                    fixed = TRUE)),
          any(failed_checks$check == "result complete" & failed_checks$item == "RQ3" &
                failed_checks$status == "FAIL"))
check_manifest()
cat("PASS: synthetic read-back, frozen inputs, OSF export, resume, report rebuild and failed-block regression.\n")
if ("--keep" %in% args) {
  cat("Output kept:", out, "\n")
} else {
  unlink(out, recursive = TRUE)
}
