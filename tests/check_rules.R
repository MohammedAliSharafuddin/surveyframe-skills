# tests/check_rules.R: checks that the real-data rule is present wherever an
# assistant may start, and that the installed skills ship no data files.
#
# Test script for this repository.
#
# Usage (from the repo root):
#   Rscript tests/check_rules.R
#   Rscript tests/check_rules.R --help
#
# Checks: every SKILL.md under skills/ and browser/ has a "## Real data only"
# section with the 4 shared rules from AGENTS.md, GEMINI.md matches AGENTS.md,
# README.md opens with the rule, the study status template and its copy in the
# start skill match, and no file under skills/ is a CSV, TSV or data file
# other than skills/MANIFEST.tsv.
# Writes: nothing.
#
# Exit status: 0 every check passes; 1 at least 1 check failed; 2 could not run.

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
if (!file.exists("AGENTS.md") || !dir.exists("skills")) stop("Run this from the repo root.", call. = FALSE)

read <- function(p) readLines(p, warn = FALSE, encoding = "UTF-8")
agents <- read("AGENTS.md")
from <- which(agents == "## Real data only")
to <- which(startsWith(agents, "## "))
to <- to[to > from][1L]
shared <- agents[seq(from, to - 1L)]
shared <- shared[startsWith(shared, "- ")]
if (length(shared) != 4L) stop("AGENTS.md should hold 4 shared rules under Real data only.", call. = FALSE)

results <- data.frame(check = character(), status = character())
add <- function(check, ok) results[nrow(results) + 1L, ] <<- c(check, if (ok) "PASS" else "FAIL")

skill_files <- c(Sys.glob("skills/*/SKILL.md"), Sys.glob("browser/*/SKILL.md"))
for (f in skill_files) {
  lines <- read(f)
  add(paste(f, "has a Real data only section"), "## Real data only" %in% lines)
  add(paste(f, "carries the 4 shared rules"), all(shared %in% lines))
}
add("GEMINI.md matches AGENTS.md", identical(read("GEMINI.md"), agents))
add("README.md opens with the rule", any(startsWith(utils::head(read("README.md"), 5L), "**Real data only.**")))
add("STUDY_STATUS.md matches the start skill's copy",
    identical(read("STUDY_STATUS.md"), read("skills/surveyframe-start/references/study-status.md")))
data_like <- list.files("skills", recursive = TRUE, pattern = "\\.(csv|tsv|sav|dta|xlsx?|rds|sframe)$",
                        ignore.case = TRUE)
data_like <- setdiff(data_like, "MANIFEST.tsv")
add("skills/ ships no data files", length(data_like) == 0L)
if (length(data_like)) cat("Data files under skills/:", paste(data_like, collapse = ", "), "\n")

failed <- results$status == "FAIL"
for (i in seq_len(nrow(results))) cat(sprintf("%-5s %s\n", results$status[i], results$check[i]))
cat(sprintf("%d checks: %d PASS, %d FAIL.\n", nrow(results), sum(!failed), sum(failed)))
quit(status = as.integer(any(failed)), save = "no")
