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
# other than skills/MANIFEST.tsv. It also checks the 2 ways into a study: the
# start skill and the browser skill route a general question to an OpenAlex
# offer and a set of papers to a register, and the topic route keeps the
# sentence to use when no search can run. Every SKILL.md, AGENTS.md and
# GEMINI.md opens with the same "Read first" rules within its first 30 lines,
# and the start skill asks for authors and ORCID iDs. The fixes from the
# 2026-12-15 stress test are checked too: the Say only what happened rules,
# blank screening marks, a named web search, ethics before fielding, a planned
# n from a power analysis, labelled fixtures and the README's Colab and Gemini
# setup, and the population and sample size rules in the method check.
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

rf_from <- which(agents == "## Read first")
core <- agents[seq(rf_from + 3L, rf_from + 7L)]
if (length(rf_from) != 1L || !all(startsWith(core, "- "))) {
  stop("AGENTS.md should open with a Read first section of 6 rules.", call. = FALSE)
}
for (f in c(skill_files, "AGENTS.md", "GEMINI.md")) {
  top <- utils::head(read(f), 30L)
  add(paste(f, "has the Read first rules in its first 30 lines"),
      "## Read first" %in% top && all(core %in% top))
}
start_skill <- paste(read("skills/surveyframe-start/SKILL.md"), collapse = "\n")
add("the start skill asks for authors and ORCID iDs",
    grepl("## The 4 start questions", start_skill, fixed = TRUE) && grepl("ORCID iD", start_skill, fixed = TRUE))

first_steps <- paste(read("skills/surveyframe-start/references/first-steps.md"), collapse = "\n")
add("first-steps.md has both ways in", grepl("Step 1A. Register the papers", first_steps, fixed = TRUE) &&
      grepl("Step 1B. First search from a general question", first_steps, fixed = TRUE))
add("first-steps.md says when no search can run",
    grepl("I could not search OpenAlex from this chat", first_steps, fixed = TRUE))
add("first-steps.md bars sorting by citation count", grepl("never sort by citation count", first_steps, fixed = TRUE))
for (f in c("skills/surveyframe-start/SKILL.md", "browser/surveyframe-browser/SKILL.md")) {
  skill <- paste(read(f), collapse = "\n")
  add(paste(f, "routes a general question to the OpenAlex offer"),
      grepl("I want to study airport service quality in the Maldives", skill, fixed = TRUE) &&
        grepl("Step 1B", skill, fixed = TRUE))
  add(paste(f, "routes a set of papers to the register"), grepl("Step 1A", skill, fixed = TRUE))
}

# Fixes from the 2026-12-15 stress test: honest reporting, screening by the
# student, ethics before fielding, planned n allowed, labelled fixtures, Colab
# setup and raw links for Gemini.
for (f in c("skills/surveyframe-start/SKILL.md", "browser/surveyframe-browser/SKILL.md")) {
  skill <- paste(read(f), collapse = "\n")
  add(paste(f, "has the Say only what happened rules"),
      grepl("## Say only what happened", skill, fixed = TRUE) &&
        grepl("Never call a paper `verified`", skill, fixed = TRUE) &&
        grepl("DOI not checked", skill, fixed = TRUE) &&
        grepl("A web search is not an OpenAlex search", skill, fixed = TRUE) &&
        grepl("unless a tool result in this session shows it", skill, fixed = TRUE) &&
        grepl("quote the instruction", skill, fixed = TRUE))
  add(paste(f, "allows a planned n from a stated power analysis"),
      grepl("stated power analysis", skill, fixed = TRUE))
  add(paste(f, "never takes an author's name from the signed-in account"),
      grepl("signed-in account", skill, fixed = TRUE))
  add(paste(f, "puts ethics before fielding"), grepl("Ethics", skill, fixed = TRUE) &&
        grepl("first pending stage", skill, fixed = TRUE))
}
add("the start skill asks for 1 mark per record and pre-marks none",
    grepl("Never pre-mark a record", start_skill, fixed = TRUE) &&
      grepl("never accept 1 word for the whole set", start_skill, fixed = TRUE))
add("first-steps.md leaves the mark blank and names a web search",
    grepl("a blank `Mark` column", first_steps, fixed = TRUE) &&
      grepl("Only a general web search", first_steps, fixed = TRUE) &&
      !grepl("a suggested mark", first_steps, fixed = TRUE))
add("first-steps.md says when few records match", grepl("When few or none of the records match", first_steps, fixed = TRUE))
add("AGENTS.md has the Say only what happened rules", "## Say only what happened" %in% agents)
add("tests/fixtures is labelled never study data",
    file.exists("tests/fixtures/README.md") && "# Never study data" %in% read("tests/fixtures/README.md"))
readme <- paste(read("README.md"), collapse = "\n")
add("README gives Gemini raw links and a Colab setup cell",
    grepl("raw.githubusercontent.com/MohammedAliSharafuddin/surveyframe-skills", readme, fixed = TRUE) &&
      grepl("colab_setup.py: run first, and again after every runtime reset", readme, fixed = TRUE))

# Fixes from the 2026-12-15 Qwen rerun: a failed call is not a search, only
# scholarly records are candidates, no padding, full titles, no contact email,
# and "put my name" still asks for the name.
for (f in c("skills/surveyframe-start/SKILL.md", "browser/surveyframe-browser/SKILL.md")) {
  skill <- paste(read(f), collapse = "\n")
  add(paste(f, "says a failed call is not a search"),
      grepl("A call that failed is not a search", skill, fixed = TRUE) &&
        grepl("My OpenAlex call failed", skill, fixed = TRUE) &&
        grepl("Found by", skill, fixed = TRUE))
  add(paste(f, "keeps web pages out of the candidates table and never pads"),
      grepl("never go in a candidates table", skill, fixed = TRUE) &&
        grepl("say the field is thin first", skill, fixed = TRUE))
  add(paste(f, "asks for the name when told to put my name"),
      grepl("put my name", skill, fixed = TRUE))
  add(paste(f, "sends no mailto and names the sandbox"),
      grepl("`mailto`", skill, fixed = TRUE) && grepl("this chat's sandbox", skill, fixed = TRUE))
}
add("first-steps.md has a Python route, a failed-call rule and full titles",
    grepl("Python runs here but not R", first_steps, fixed = TRUE) &&
      grepl("A failed call is not a search", first_steps, fixed = TRUE) &&
      grepl("Only scholarly records are candidates", first_steps, fixed = TRUE) &&
      grepl("Never shorten or reword a title", first_steps, fixed = TRUE) &&
      grepl("title in full, authors, year, DOI or OpenAlex ID, found by", first_steps, fixed = TRUE))
add("AGENTS.md says a failed call is not a search and asks for put my name",
    any(grepl("A call that failed is not a search", agents, fixed = TRUE)) &&
      any(grepl("put my name", agents, fixed = TRUE)))

# Population and sample size, from the 2026-12-15 sample size test: a
# population figure only from an opened source, the planned n after the
# analysis plan, 384 explained, a sensitivity analysis for a smaller n, and
# cut titles named as cut.
method_check <- paste(read("skills/surveyframe-start/references/method-check.md"), collapse = "\n")
for (f in c("skills/surveyframe-start/SKILL.md", "browser/surveyframe-browser/SKILL.md")) {
  skill <- paste(read(f), collapse = "\n")
  add(paste(f, "sets the planned n after the analysis plan and explains 384"),
      grepl("The planned n comes after the analysis plan", skill, fixed = TRUE) &&
        grepl("384 is Cochran's figure", skill, fixed = TRUE))
  add(paste(f, "takes a population size only from an opened source"),
      grepl("A population size comes only from a source opened in this session", skill, fixed = TRUE))
  add(paste(f, "names a cut title as cut"),
      grepl("title cut in search result", skill, fixed = TRUE))
}
add("method-check.md covers population, 384 and a smaller n",
    grepl("## Population and sample size", method_check, fixed = TRUE) &&
      grepl("Never give a figure from memory", method_check, fixed = TRUE) &&
      grepl("A search result's snippet is not an opened source", method_check, fixed = TRUE) &&
      grepl("Never give a target n before the test is known", method_check, fixed = TRUE) &&
      grepl("Cochran's formula", method_check, fixed = TRUE) &&
      grepl("Run a sensitivity analysis", method_check, fixed = TRUE) &&
      grepl("exploratory or a pilot", method_check, fixed = TRUE) &&
      grepl("State the limitation", method_check, fixed = TRUE))
add("AGENTS.md covers population, planned n and cut titles",
    any(grepl("384 is Cochran's figure", agents, fixed = TRUE)) &&
      any(grepl("title cut in search result", agents, fixed = TRUE)))

failed <- results$status == "FAIL"
for (i in seq_len(nrow(results))) cat(sprintf("%-5s %s\n", results$status[i], results$check[i]))
cat(sprintf("%d checks: %d PASS, %d FAIL.\n", nrow(results), sum(!failed), sum(failed)))
quit(status = as.integer(any(failed)), save = "no")
