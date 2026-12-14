# skills/surveyframe-start/scripts/new_study.R: create a new study folder with a study status record.
#
# Usage:
#   Rscript new_study.R [--allow-temporary] NEW_STUDY_DIR ["Study title"]
#   Rscript new_study.R --help
#
# Creates NEW_STUDY_DIR with start/, sources/, design/ and evidence/, and
# writes STUDY_STATUS.md from references/study-status.md with the title and
# current stage filled in. Refuses a folder that already exists.
# In Google Colab it refuses a folder outside Google Drive, because Colab deletes
# its local disk when the runtime resets. Mount Drive first, or pass
# --allow-temporary to accept the loss.
# Needs base R only.
# Exit status: 0 folder created, 1 not used, 2 could not run.

args <- commandArgs(trailingOnly = TRUE)
self_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (length(args) == 1L && args[[1L]] %in% c("--help", "-h")) {
  header <- readLines(self_path, warn = FALSE)
  cat(sub("^# ?", "", header[seq_len(which(!startsWith(header, "#"))[1L] - 1L)]),
      sep = "\n")
  quit(status = 0, save = "no")
}
options(error = function() quit(status = 2, save = "no"))

allow_temporary <- "--allow-temporary" %in% args
args <- args[args != "--allow-temporary"]
if (!length(args) %in% c(1L, 2L) || !nzchar(trimws(args[[1L]]))) {
  stop("Supply a new study folder and an optional title. See --help.", call. = FALSE)
}
study <- args[[1L]]
title <- if (length(args) == 2L) trimws(args[[2L]]) else ""
if (file.exists(study)) {
  stop("The folder already exists. Choose a new folder: ", study, call. = FALSE)
}

in_colab <- nzchar(Sys.getenv("COLAB_RELEASE_TAG")) || dir.exists("/content/sample_data")
target <- file.path(normalizePath(dirname(study), mustWork = FALSE), basename(study))
if (in_colab && !startsWith(target, "/content/drive/") && !allow_temporary) {
  stop("This is Google Colab, which deletes files outside Google Drive when the runtime resets.\n",
       "Mount Drive in a Python cell with: from google.colab import drive; drive.mount('/content/drive')\n",
       "Then create the study under /content/drive/MyDrive/, for example ",
       "/content/drive/MyDrive/surveyframe/", basename(study), call. = FALSE)
}

template <- file.path(dirname(normalizePath(self_path)), "..", "references", "study-status.md")
if (!file.exists(template)) stop("The study status template is missing: ", template, call. = FALSE)
status <- readLines(template, warn = FALSE)

title_line <- grep("^- Study title, problem and provisional contribution:", status)
stage_line <- grep("^- Current task, completed stages and next action:", status)
if (length(title_line) != 1L || length(stage_line) != 1L) {
  stop("The study status template has changed. Update new_study.R.", call. = FALSE)
}
if (nzchar(title)) {
  status[title_line] <- paste0("- Study title, problem and provisional contribution: ",
                               title, ". Problem and contribution pending")
}
status[stage_line] <- paste0("- Current task, completed stages and next action: ",
                             "stage 1, open the study. Next: answer the 4 start questions ",
                             "(created ", format(Sys.Date()), ")")

for (sub_dir in c("start", "sources", "design", "evidence")) {
  dir.create(file.path(study, sub_dir), recursive = TRUE)
}
writeLines(status, file.path(study, "STUDY_STATUS.md"))
cat("Created ", study, " with start/, sources/, design/, evidence/ and STUDY_STATUS.md\n", sep = "")
cat("Study folder: ", target, "\n", sep = "")
cat("This study has no responses yet. Analysis waits for real responses, and none are simulated.\n")
quit(status = 0, save = "no")
