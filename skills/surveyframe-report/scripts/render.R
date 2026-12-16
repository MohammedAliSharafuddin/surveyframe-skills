# skills/surveyframe-report/scripts/render.R: renders a report from saved surveyframe evidence, with a plain
# Markdown fallback when Quarto is absent.
#
# Usage:
#   Rscript render.R --evidence DIR --output DIR [--format md|html|docx|pdf]
#   Rscript render.R --help
#
# --evidence must hold apa-results.tsv and run-summary.tsv from run_plan.R.
# --output must be a new or empty directory. --format defaults to html.
# Choose md to write Markdown without invoking Quarto.
# Writes to --output: report.qmd, the rendered report or report.md, and logs.
#
# Exit status: 0 rendered; 2 could not run (bad arguments, missing evidence,
# or Quarto failed; see the saved logs).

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

evidence <- value_after("--evidence")
output <- value_after("--output")
format <- value_after("--format")
if (is.na(format)) format <- "html"
allowed <- c("md", "html", "docx", "pdf")
if (is.na(evidence) || is.na(output)) {
  stop("Required: --evidence DIR --output DIR [--format md|html|docx|pdf]",
       call. = FALSE)
}
if (!format %in% allowed) stop("Unsupported format", call. = FALSE)
apa_path <- file.path(evidence, "apa-results.tsv")
summary_path <- file.path(evidence, "run-summary.tsv")
if (!file.exists(apa_path) || !file.exists(summary_path)) {
  stop("Evidence must contain apa-results.tsv and run-summary.tsv", call. = FALSE)
}
if (dir.exists(output) && length(list.files(output, all.files = TRUE,
                                            no.. = TRUE)) > 0L) {
  stop(sprintf("Output directory is not empty: %s", output), call. = FALSE)
}
dir.create(output, recursive = TRUE, showWarnings = FALSE)

apa <- utils::read.delim(apa_path, quote = "\"", check.names = FALSE, na.strings = NULL,
                         stringsAsFactors = FALSE)
if (!all(c("result_id", "apa_text") %in% names(apa))) {
  stop("apa-results.tsv lacks result_id or apa_text", call. = FALSE)
}
if (!"report_text" %in% names(apa)) {
  apa$report_text <- ifelse(nzchar(trimws(apa$apa_text)), apa$apa_text,
                            "Analysis unavailable: the saved evidence has no result sentence.")
}
body <- unlist(lapply(seq_len(nrow(apa)), function(i) {
  c(sprintf("## %s", apa$result_id[[i]]), "", apa$report_text[[i]], "")
}), use.names = FALSE)
markdown <- c(
  "# Results", "", body,
  "# Evidence", "",
  "This report was generated from the saved analysis evidence listed in the accompanying run summary."
)
quarto <- Sys.which("quarto")
if (format == "md") {
  writeLines(markdown, file.path(output, "report.md"), useBytes = TRUE)
  writeLines(c("renderer\tplain_markdown", "format\tmd"),
             file.path(output, "render-summary.tsv"), useBytes = TRUE)
  cat(sprintf("Saved Markdown report in %s\n", output))
} else {
  qmd <- c("---", 'title: "Survey analysis report"', sprintf("format: %s", format),
           "---", "", markdown)
  qmd_path <- file.path(output, "report.qmd")
  writeLines(qmd, qmd_path, useBytes = TRUE)
}

if (format != "md" && nzchar(quarto)) {
  status <- system2(quarto, c("render", shQuote(qmd_path), "--output-dir", shQuote(output)),
                    stdout = file.path(output, "quarto-stdout.txt"),
                    stderr = file.path(output, "quarto-stderr.txt"))
  if (status != 0L) stop("Quarto rendering failed; inspect saved logs", call. = FALSE)
  writeLines(c("renderer\tquarto", sprintf("format\t%s", format)),
             file.path(output, "render-summary.tsv"), useBytes = TRUE)
  cat(sprintf("Rendered %s report in %s\n", format, output))
} else if (format != "md") {
  writeLines(markdown, file.path(output, "report.md"), useBytes = TRUE)
  writeLines(c("renderer\tplain_fallback", "reason\tquarto_not_found"),
             file.path(output, "render-summary.tsv"), useBytes = TRUE)
  cat(sprintf("Quarto not found; saved plain report in %s\n", output))
}
