# scripts/build_browser_skill.R: builds browser/surveyframe-browser.zip, the skill
# people upload to ChatGPT, Gemini or Claude, or checks the zip against its
# sources. The zip holds browser/surveyframe-browser/SKILL.md and copies of
# the shared references, so each reference has 1 source under skills/.
#
# Maintainer script for this repository. A study never needs to run it.
#
# Usage (from the repo root):
#   Rscript scripts/build_browser_skill.R           write the zip
#   Rscript scripts/build_browser_skill.R --check   compare the zip with its sources
#   Rscript scripts/build_browser_skill.R --help
#
# Writes: browser/surveyframe-browser.zip (not in --check mode).
#
# Exit status: 0 written, or the zip matches its sources; 1 --check found a
# file that differs, is missing or is extra; 2 could not run (not at the repo
# root, no zip program, no zip to check, or R older than 4.5.0 without the
# openssl package).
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

name <- "surveyframe-browser"
skill_md <- file.path("browser", name, "SKILL.md")
zip_path <- file.path("browser", paste0(name, ".zip"))
if (!file.exists(skill_md)) stop("Run this from the repo root.", call. = FALSE)
sha256_files <- function(paths) {
  if (exists("sha256sum", envir = asNamespace("tools"))) {
    return(unname(tools::sha256sum(paths)))
  }
  if (!requireNamespace("openssl", quietly = TRUE)) {
    stop("Hashing needs R 4.5.0 or later, or the openssl package.", call. = FALSE)
  }
  vapply(paths, function(p) {
    con <- file(p, "rb"); on.exit(close(con))
    as.character(openssl::sha256(con))
  }, character(1), USE.NAMES = FALSE)
}

# Path inside the skill folder, then its source in the repository.
sources <- c(
  "SKILL.md"                      = skill_md,
  "references/wording-failures.md"  = "skills/surveyframe-design/references/wording-failures.md",
  "references/item-sources.md"      = "skills/surveyframe-design/references/item-sources.md",
  "references/objective-map.md"     = "skills/surveyframe-design/references/objective-map.md",
  "references/analysis-methods.md"  = "skills/surveyframe-design/references/analysis-methods.md",
  "references/platform-exports.md"  = "skills/surveyframe-bridge/references/platform-exports.md",
  "references/apa7-rules.md"        = "skills/surveyframe-report/references/apa7-rules.md",
  "references/stage-map.md"         = "skills/surveyframe-start/references/stage-map.md",
  "references/first-steps.md"       = "skills/surveyframe-start/references/first-steps.md",
  "references/method-check.md"      = "skills/surveyframe-start/references/method-check.md",
  "references/study-status.md"      = "STUDY_STATUS.md"
)
missing <- sources[!file.exists(sources)]
if (length(missing)) stop("Missing source: ", paste(missing, collapse = ", "), call. = FALSE)
digest <- sha256_files

if ("--check" %in% args) {
  if (!file.exists(zip_path)) stop("No ", zip_path, " to check.", call. = FALSE)
  tmp <- tempfile("browser-check-")
  utils::unzip(zip_path, exdir = tmp)
  inside <- sort(list.files(file.path(tmp, name), recursive = TRUE, all.files = TRUE))
  expected <- sort(names(sources))
  extra <- setdiff(inside, expected)
  absent <- setdiff(expected, inside)
  both <- intersect(expected, inside)
  changed <- both[digest(file.path(tmp, name, both)) != digest(sources[both])]
  for (p in extra) cat("EXTRA  ", p, "\n")
  for (p in absent) cat("MISSING", p, "\n")
  for (p in changed) cat("CHANGED", p, "\n")
  if (length(extra) + length(absent) + length(changed)) {
    cat("The zip differs from its sources. Rebuild with scripts/build_browser_skill.R.\n")
    quit(status = 1, save = "no")
  }
  cat(sprintf("%s matches its %d sources.\n", zip_path, length(sources)))
  quit(status = 0, save = "no")
}

if (!nzchar(Sys.which("zip"))) stop("No zip program on the PATH.", call. = FALSE)
stage <- tempfile("browser-build-")
dir.create(file.path(stage, name, "references"), recursive = TRUE)
ok <- file.copy(sources, file.path(stage, name, names(sources)))
if (!all(ok)) stop("Could not copy the sources.", call. = FALSE)
out <- file.path(normalizePath(dirname(zip_path)), basename(zip_path))
if (file.exists(out)) invisible(file.remove(out))
old <- setwd(stage)
status <- system2("zip", c("-q", "-X", "-r", shQuote(out), name))
setwd(old)
if (status != 0) stop("zip failed with status ", status, call. = FALSE)
cat(sprintf("Wrote %s: %d files.\n", zip_path, length(sources)))
