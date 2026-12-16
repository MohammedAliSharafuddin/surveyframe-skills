# skills/surveyframe-bridge/scripts/map_columns.R: proposes a column crosswalk for an exported response file.
# Every proposal requires researcher review.
#
# Usage:
#   Rscript map_columns.R --input responses.csv --platform qualtrics \
#     --output crosswalk.csv
#   Rscript map_columns.R --help
#
# --platform: qualtrics, limesurvey, redcap, google-forms, surveymonkey or kobo.
# Writes: the --output CSV, one row per source column, every decision REVIEW.
# Columns that share a LimeSurvey or Qualtrics question stem get a note.
#
# Exit status: 1 crosswalk written and awaiting the researcher's decisions
# (the normal result: no mapping is ever approved by this script);
# 2 could not run (bad arguments, unknown platform, unreadable input).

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

input <- value_after("--input")
platform <- tolower(value_after("--platform"))
output <- value_after("--output")

allowed <- c("qualtrics", "limesurvey", "redcap", "google-forms",
             "surveymonkey", "kobo")

if (is.na(input) || is.na(platform) || is.na(output)) {
  stop("Required: --input FILE --platform PLATFORM --output FILE", call. = FALSE)
}
if (!platform %in% allowed) {
  stop(sprintf("Platform must be one of: %s", paste(allowed, collapse = ", ")),
       call. = FALSE)
}
if (!file.exists(input)) stop(sprintf("Input does not exist: %s", input), call. = FALSE)

first_line <- readLines(input, n = 1L, warn = FALSE)
separator <- if (grepl("\\t", first_line)) "\t" else ","
data <- utils::read.table(
  input,
  header = TRUE,
  sep = separator,
  quote = "\"",
  comment.char = "",
  check.names = FALSE,
  nrows = 5L,
  stringsAsFactors = FALSE
)

source_name <- names(data)
normalise <- function(x) {
  x <- tolower(trimws(x))
  x <- gsub("[^a-z0-9]+", "_", x)
  x <- gsub("^_+|_+$", "", x)
  x <- gsub("_+", "_", x)
  ifelse(nzchar(x), x, "unnamed")
}

metadata_patterns <- list(
  qualtrics = "^(startdate|enddate|status|ipaddress|progress|duration|finished|recordeddate|responseid|recipient|location|distributionchannel|userlanguage)",
  limesurvey = "^(id|submitdate|lastpage|startlanguage|seed|startdate|datestamp|ipaddr|refurl)$",
  redcap = "^(record_id|redcap_event_name|redcap_repeat_instrument|redcap_repeat_instance)$|_complete$",
  `google-forms` = "^(timestamp|email address|score)$",
  surveymonkey = "^(respondent id|collector id|start date|end date|ip address|email address|first name|last name|custom data)",
  kobo = "^(_id|_uuid|_submission_time|_validation_status|_notes|_status|_submitted_by|_tags|_index)$"
)

is_metadata <- grepl(metadata_patterns[[platform]], source_name, ignore.case = TRUE)
proposed <- normalise(source_name)
proposed[is_metadata] <- ""

# Sub-columns that share a question stem, such as LimeSurvey Q02_SQ001 and
# Q02_SQ002 or Qualtrics Q4_1 and Q4_2, may be 1 multi-select or array
# question. They are noted for the researcher and never grouped here.
stem_patterns <- c(limesurvey = "^(.+?)(_SQ[0-9]+|\\[SQ[0-9]+\\])$", qualtrics = "^(.+)_([0-9]+)$")
group_note <- rep("", length(source_name))
if (platform %in% names(stem_patterns)) {
  has_stem <- grepl(stem_patterns[[platform]], source_name) & !is_metadata
  stem <- ifelse(has_stem, sub(stem_patterns[[platform]], "\\1", source_name), NA_character_)
  sizes <- table(stem[has_stem])
  grouped <- has_stem & stem %in% names(sizes)[sizes >= 2]
  group_note[grouped] <- sprintf(
    "1 of %d columns sharing stem %s: possibly 1 multi-select or array question. Confirm the layout before mapping.",
    as.integer(sizes[stem[grouped]]), stem[grouped])
}

crosswalk <- data.frame(
  source_column = source_name,
  proposed_item_id = proposed,
  role = ifelse(is_metadata, "platform_metadata", "candidate_item"),
  mapping_basis = ifelse(
    is_metadata,
    sprintf("known %s metadata name", platform),
    "normalised header only; meaning not confirmed"
  ),
  decision = "REVIEW",
  confirmed_item_id = "",
  value_map = "",
  notes = group_note,
  stringsAsFactors = FALSE
)

dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
utils::write.csv(crosswalk, output, row.names = FALSE, na = "")
cat(sprintf("Wrote %d REVIEW rows to %s\n", nrow(crosswalk), output))
cat("No mapping is approved until the researcher records a decision.\n")
quit(status = 1L, save = "no")
