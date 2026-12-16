# skills/surveyframe-report/scripts/check_numbers.R: checks that every number in a draft appears in the saved
# evidence, and that every saved APA sentence appears in the draft unchanged.
#
# Usage:
#   Rscript check_numbers.R --draft FILE --evidence DIR --output FILE
#   Rscript check_numbers.R --help
#
# Writes: the --output TSV with check, item and PASS or FAIL per row.
#
# Exit status: 0 every check passed; 1 at least one FAIL, which the
# researcher must resolve; 2 could not run (bad arguments, missing evidence).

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

draft <- value_after("--draft")
evidence <- value_after("--evidence")
output <- value_after("--output")
if (is.na(draft) || is.na(evidence) || is.na(output)) {
  stop("Required: --draft FILE --evidence DIR --output FILE", call. = FALSE)
}
if (!file.exists(draft) || !dir.exists(evidence)) stop("Input does not exist", call. = FALSE)

extract_numbers <- function(text) {
  matches <- gregexpr("(?<![A-Za-z])[-+]?(?:[0-9]+(?:\\.[0-9]+)?|\\.[0-9]+)(?:[eE][-+]?[0-9]+)?%?", text,
                      perl = TRUE)
  unique(unlist(regmatches(text, matches), use.names = FALSE))
}
read_text <- function(path) paste(readLines(path, warn = FALSE), collapse = "\n")

evidence_files <- list.files(evidence, recursive = TRUE, full.names = TRUE)
evidence_files <- evidence_files[!dir.exists(evidence_files)]
text_files <- evidence_files[grepl("\\.(tsv|csv|txt|md|json|qmd)$", evidence_files,
                                   ignore.case = TRUE)]
evidence_text <- paste(vapply(text_files, read_text, character(1)), collapse = "\n")
draft_text <- read_text(draft)
draft_numbers <- extract_numbers(draft_text)
evidence_numbers <- extract_numbers(evidence_text)
supported <- draft_numbers %in% evidence_numbers
number_result <- data.frame(
  check = "number",
  item = draft_numbers,
  status = ifelse(supported, "PASS", "FAIL"),
  stringsAsFactors = FALSE
)
if (nrow(number_result) == 0L) {
  number_result <- data.frame(check = "number", item = "", status = "PASS")
}

apa_path <- file.path(evidence, "apa-results.tsv")
if (!file.exists(apa_path)) stop("Evidence lacks apa-results.tsv", call. = FALSE)
apa <- utils::read.delim(apa_path, quote = "\"", check.names = FALSE, na.strings = NULL,
                         stringsAsFactors = FALSE)
if (!nrow(apa) || !all(c("result_id", "apa_text") %in% names(apa))) {
  stop("apa-results.tsv lacks result_id or apa_text", call. = FALSE)
}
report_text <- if ("report_text" %in% names(apa)) apa$report_text else apa$apa_text
complete <- if ("status" %in% names(apa)) apa$status == "complete" else nzchar(trimws(apa$apa_text))
wording_supported <- vapply(report_text, function(sentence) {
  nzchar(trimws(sentence)) && grepl(sentence, draft_text, fixed = TRUE)
}, logical(1))
wording_result <- data.frame(
  check = "wording",
  item = apa$result_id,
  status = ifelse(wording_supported, "PASS", "FAIL"),
  stringsAsFactors = FALSE
)
disposition <- data.frame(check = rep("result complete", nrow(apa)),
                          item = apa$result_id,
                          status = ifelse(complete, "PASS", "FAIL"))
result <- rbind(number_result, wording_result, disposition)
dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
utils::write.table(result, output, sep = "\t", row.names = FALSE, quote = FALSE)
fail_count <- sum(result$status == "FAIL")
cat(sprintf(
  "Checked %d unique numbers and %d saved sentences; %d failures.\n",
  length(draft_numbers), nrow(wording_result), fail_count
))
quit(status = if (fail_count == 0L) 0L else 1L, save = "no")
