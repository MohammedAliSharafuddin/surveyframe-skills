# scripts/stage_literature.R: preserve reviewed, locally supplied Creative Commons PDFs.
#
# Usage:
#   Rscript scripts/stage_literature.R SCREENING.tsv NEW_OUTPUT_DIR
#   Rscript scripts/stage_literature.R --help
#
# Columns: id, decision, licence, version, source_url, licence_evidence, pdf_path.
# Decisions: INCLUDE, EXCLUDE or HOLD. Only INCLUDE rows are copied.
# Relative PDF paths are resolved from the screening file. The reviewer supplies
# copy-specific licence evidence. The script checks fields and PDF signatures.
# Writes pdfs/, screening.tsv and summary.tsv. Exit 1 indicates no inclusions.
# Exit status 2 means invalid input or a copy failure.

args <- commandArgs(trailingOnly = TRUE)
self_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])
if (length(args) == 1L && args[[1L]] %in% c("--help", "-h")) {
  header <- readLines(self_path, warn = FALSE)
  cat(sub("^# ?", "", header[seq_len(which(!startsWith(header, "#"))[1L] - 1L)]),
      sep = "\n")
  quit(status = 0, save = "no")
}
options(error = function() quit(status = 2, save = "no"))
if (length(args) != 2L || !file.exists(args[[1L]]) || !nzchar(args[[2L]]) ||
    file.exists(args[[2L]])) stop("Supply an existing screening TSV and a new output directory.",
                                call. = FALSE)
input <- normalizePath(args[[1L]], mustWork = TRUE)
review <- utils::read.delim(input, colClasses = "character", check.names = FALSE,
                             na.strings = NULL, quote = "\"")
required <- c("id", "decision", "licence", "version", "source_url", "licence_evidence", "pdf_path")
if (!all(required %in% names(review)) || any(!grepl("^[A-Za-z0-9][A-Za-z0-9_-]*$", review$id)) ||
    anyDuplicated(tolower(review$id)) || any(!review$decision %in% c("INCLUDE", "EXCLUDE", "HOLD"))) {
  stop("Use unique safe IDs, all required columns and explicit screening decisions.", call. = FALSE)
}
keep <- review$decision == "INCLUDE"
included <- review[keep, , drop = FALSE]
if (any(!grepl("^cc(-by(-nc)?(-nd|-sa)?|0)$", tolower(included$licence))) ||
    any(!grepl("^https://[^[:space:]]+$", included$source_url)) ||
    any(!nzchar(trimws(included$version))) ||
    any(!nzchar(trimws(included$licence_evidence))) ||
    any(!nzchar(trimws(included$pdf_path)))) {
  stop("Each inclusion needs a CC licence, HTTPS source, version, licence evidence and PDF path.",
       call. = FALSE)
}
paths <- included$pdf_path
relative <- !grepl("^(/|[A-Za-z]:[/\\\\])", paths)
paths[relative] <- file.path(dirname(input), paths[relative])
pdf_signature <- function(path) {
  if (!file.exists(path) || dir.exists(path)) return(FALSE)
  con <- file(path, "rb")
  on.exit(close(con))
  identical(readBin(con, "raw", 5L), charToRaw("%PDF-"))
}
if (!all(vapply(paths, pdf_signature, logical(1)))) {
  stop("At least one included path is missing or lacks a PDF signature.", call. = FALSE)
}
output <- args[[2L]]
if (!dir.create(file.path(output, "pdfs"), recursive = TRUE)) stop("Cannot create output directory.")
review$saved_pdf <- review$pdf_md5 <- rep("", nrow(review))
review$saved_pdf[keep] <- paste0("pdfs/", included$id, ".pdf")
destinations <- file.path(output, review$saved_pdf[keep])
if (length(paths) && !all(file.copy(paths, destinations))) stop("Could not copy all PDFs.")
review$pdf_md5[keep] <- unname(tools::md5sum(destinations))
utils::write.table(review, file.path(output, "screening.tsv"), sep = "\t",
                   row.names = FALSE, qmethod = "double")
summary <- data.frame(target = 50L, included = sum(keep), shortfall = max(0L, 50L - sum(keep)),
                      held = sum(review$decision == "HOLD"))
utils::write.table(summary, file.path(output, "summary.tsv"), sep = "\t", row.names = FALSE)
cat(sprintf("Staged %d approved PDFs. Shortfall against 50: %d.\n", summary$included, summary$shortfall))
quit(status = as.integer(!sum(keep)), save = "no")
