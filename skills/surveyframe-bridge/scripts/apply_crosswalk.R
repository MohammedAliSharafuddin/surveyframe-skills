# skills/surveyframe-bridge/scripts/apply_crosswalk.R: apply an approved header mapping to a CSV copy.
#
# Usage:
#   Rscript apply_crosswalk.R RAW.csv APPROVED.csv STUDY.sframe NEW_OUTPUT_DIR
#   Rscript apply_crosswalk.R --help
#
# APPROVED.csv uses the map_columns.R columns. APPROVE or CHANGE keeps a column
# under confirmed_item_id. DROP omits it. REVIEW and HOLD block conversion.
# This helper handles header mappings only. A non-empty value_map blocks it.
# Writes checked responses.csv and conversion.tsv in a new output directory.
# Exit status: 0 saved, 1 unresolved mapping, 2 could not run.

args <- commandArgs(trailingOnly = TRUE)
self_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])
if (length(args) == 1L && args[[1L]] %in% c("--help", "-h")) {
  header <- readLines(self_path, warn = FALSE)
  cat(sub("^# ?", "", header[seq_len(which(!startsWith(header, "#"))[1L] - 1L)]),
      sep = "\n")
  quit(status = 0, save = "no")
}
options(error = function() quit(status = 2, save = "no"))
if (length(args) != 4L || any(!file.exists(args[1:3])) || !nzchar(args[4L]) ||
    file.exists(args[4L])) stop("Supply three existing inputs and a new output directory.",
                                call. = FALSE)
read_csv <- function(path) utils::read.csv(path, colClasses = "character",
                                          check.names = FALSE, na.strings = NULL)
raw <- read_csv(args[[1L]])
mapping <- read_csv(args[[2L]])
required <- c("source_column", "confirmed_item_id", "decision", "value_map")
if (!all(required %in% names(mapping)) || anyDuplicated(names(raw)) ||
    anyDuplicated(mapping$source_column) || !setequal(names(raw), mapping$source_column)) {
  stop("Crosswalk must cover each unique raw header exactly once.", call. = FALSE)
}
decisions <- mapping$decision
keep <- decisions %in% c("APPROVE", "CHANGE")
if (any(!decisions %in% c("APPROVE", "CHANGE", "DROP")) ||
    any(nzchar(trimws(mapping$value_map[keep])))) {
  cat("Resolve pending decisions and approve a separate conversion for any value map.\n")
  quit(status = 1, save = "no")
}
targets <- mapping$confirmed_item_id[keep]
if (!length(targets) || any(!nzchar(trimws(targets))) || anyDuplicated(targets)) {
  stop("Kept columns need unique confirmed destination names.", call. = FALSE)
}
converted <- raw[mapping$source_column[keep]]
names(converted) <- targets
instrument <- surveyframe::read_sframe(args[[3L]])
temporary <- tempfile(fileext = ".csv")
utils::write.csv(converted, temporary, row.names = FALSE, na = "")
checked <- surveyframe::read_responses(temporary, instrument = instrument,
                                       strict = TRUE, values = "error")
quality <- surveyframe::sframe_plan_quality(checked, instrument)
if (nrow(checked) != nrow(raw) || length(surveyframe::sframe_missing_columns(quality))) {
  stop("Converted responses lost rows or omit declared columns.", call. = FALSE)
}
output <- args[[4L]]
if (!dir.create(output, recursive = TRUE) ||
    !file.copy(temporary, file.path(output, "responses.csv"))) {
  stop("Could not save the verified conversion.", call. = FALSE)
}
mapping$raw_md5 <- unname(tools::md5sum(args[[1L]]))
mapping$instrument_md5 <- unname(tools::md5sum(args[[3L]]))
mapping$rows_preserved <- nrow(raw)
utils::write.table(mapping, file.path(output, "conversion.tsv"), sep = "\t",
                   row.names = FALSE, qmethod = "double")
cat(sprintf("Saved %d validated rows and conversion evidence.\n", nrow(checked)))
