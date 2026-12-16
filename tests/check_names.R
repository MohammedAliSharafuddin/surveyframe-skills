# tests/check_names.R: checks that every surveyframe function named in the skill
# pack exists in the installed package and is not superseded, and reports the
# package counts that the documentation quotes.
#
# Usage (from the repo root):
#   Rscript tests/check_names.R --output DIR
#   Rscript tests/check_names.R --help
#
# Scans R files under skills/, scripts/ and tests/ in full, and the code spans
# and fenced code blocks of every Markdown file in the repository. A name
# counts as a surveyframe name when it is called as surveyframe::name or
# surveyframe:::name, starts with sframe_ or sf_, or is exported by the
# package. Writes to DIR:
#   names.tsv     one row per file and name: status current, superseded,
#                 missing or internal
#   counts.txt    exports, superseded names, current names, function-map rows,
#                 analysis methods, validation checks on a bundled demo
#   summary.txt   a short PASS or REVIEW summary
#
# tests/names-allowlist.tsv lists file and name pairs that may name a
# superseded, internal or missing name on purpose, each with a reason. A name
# of * allows every name in that file. Prefixes such as sframe_, file names
# such as sf_item.R and names assigned in the same file are ignored.
#
# Exit status: 0 every non-current name is allowed; 1 at least 1 missing,
# superseded or internal name to review; 2 could not run.

args <- commandArgs(trailingOnly = TRUE)
self_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (any(args %in% c("--help", "-h"))) {
  header <- readLines(self_path, warn = FALSE)
  header <- header[seq_len(which(!startsWith(header, "#"))[1] - 1L)]
  cat(sub("^# ?", "", header), sep = "\n")
  quit(status = 0, save = "no")
}
options(error = function() quit(status = 2, save = "no"))

arg_value <- function(flag) {
  i <- match(flag, args)
  if (is.na(i) || i == length(args)) stop(sprintf("%s is required.", flag), call. = FALSE)
  args[i + 1L]
}
out_dir <- arg_value("--output")
if (!dir.exists("skills")) stop("Run this from the repo root.", call. = FALSE)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
suppressPackageStartupMessages(library(surveyframe))

exports <- getNamespaceExports("surveyframe")
ns_all <- ls(asNamespace("surveyframe"), all.names = TRUE)
db <- tools::Rd_db("surveyframe")
rd_field <- function(rd, tag) {
  hits <- rd[vapply(rd, attr, "", "Rd_tag") == tag]
  trimws(gsub("\\s+", " ", vapply(hits, function(x) paste(unlist(x), collapse = ""), "")))
}
superseded <- character(0)
for (rd in db) if ("superseded" %in% rd_field(rd, "\\concept"))
  superseded <- c(superseded, intersect(rd_field(rd, "\\alias"), exports))
superseded <- sort(unique(superseded))
current <- setdiff(exports, superseded)

# Files to scan.
r_files <- list.files(c("skills", "scripts", "tests"), pattern = "\\.R$",
                      recursive = TRUE, full.names = TRUE)
md_files <- list.files(".", pattern = "\\.md$", recursive = TRUE, full.names = TRUE)
md_files <- md_files[!grepl("^\\./(\\.git|node_modules)/", md_files)]
md_files <- sub("^\\./", "", md_files)

code_text <- function(f) {
  x <- readLines(f, warn = FALSE)
  if (grepl("\\.R$", f)) return(sub("#.*$", "", x))
  fence <- cumsum(grepl("^\\s*```", x)) %% 2 == 1
  spans <- regmatches(x, gregexpr("`[^`]+`", x))
  c(x[fence], unlist(spans))
}
find_names <- function(txt) {
  hits <- unlist(regmatches(txt, gregexpr("(surveyframe:::?)?[A-Za-z_][A-Za-z0-9_.]*", txt)))
  hits
}

rows <- list()
for (f in c(r_files, md_files)) {
  txt <- code_text(f)
  if (!length(txt)) next
  toks <- unique(find_names(txt))
  qualified <- grepl("^surveyframe:::?", toks)
  bare <- sub("^surveyframe:::?", "", toks)
  # Names defined in the file itself are local helpers, not package names.
  local_defs <- unlist(regmatches(txt, regexpr("^\\s*[A-Za-z_][A-Za-z0-9_.]*(?=\\s*<-)",
                                                 txt, perl = TRUE)))
  local_defs <- trimws(local_defs)
  noise <- grepl("_$", bare) | grepl("\\.R$", bare)
  keep <- !noise & (qualified | grepl("^(sframe|sf)_", bare) | bare %in% exports) &
          !(bare %in% local_defs & !qualified)
  for (i in which(keep)) {
    n <- bare[i]
    status <- if (n %in% superseded) "superseded" else if (n %in% current) "current" else
      if (n %in% ns_all) "internal" else "missing"
    rows[[length(rows) + 1L]] <- data.frame(file = f, name = n, status = status,
                                            qualified = qualified[i])
  }
}
res <- unique(do.call(rbind, rows))
res <- res[order(res$status, res$file, res$name), ]
write.table(res, file.path(out_dir, "names.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

# Counts quoted in the documentation.
fm <- readLines(file.path("skills", "surveyframe-analyse", "references", "function-map.md"))
fm_rows <- sum(grepl("^\\| `", fm))
methods <- tryCatch(surveyframe:::sframe_dispatch_methods(), error = function(e) NULL)
am <- readLines(file.path("skills", "surveyframe-design", "references", "analysis-methods.md"))
am_ids <- unique(gsub("`", "", unlist(regmatches(am, gregexpr("`[a-z_]+`", am)))))
val <- validate_sframe(sframe_demo("likert_scale")$instrument)
n_checks <- tryCatch(nrow(as.data.frame(val$checks)), error = function(e) NA)
if (is.null(n_checks) || is.na(n_checks)) n_checks <- tryCatch(length(val$checks), error = function(e) NA)

counts <- c(
  sprintf("surveyframe version: %s", packageVersion("surveyframe")),
  sprintf("exports: %d", length(exports)),
  sprintf("superseded exports: %d", length(superseded)),
  sprintf("current exports (exports minus superseded): %d", length(current)),
  sprintf("current exports starting sf_: %d", sum(startsWith(current, "sf_"))),
  sprintf("function-map.md rows (1 per help page): %d", fm_rows),
  sprintf("dispatcher methods: %s", if (is.null(methods)) "unavailable" else length(methods)),
  sprintf("method ids in analysis-methods.md: %d", length(am_ids)),
  sprintf("dispatcher methods absent from analysis-methods.md: %s",
          paste(setdiff(methods, am_ids), collapse = ", ")),
  sprintf("ids in analysis-methods.md absent from dispatcher: %s",
          paste(setdiff(am_ids, methods), collapse = ", ")),
  sprintf("validate_sframe checks on likert_scale demo: %s", n_checks),
  sprintf("validate_sframe result class: %s; fields: %s", paste(class(val), collapse = "/"),
          paste(names(val), collapse = ", "))
)
writeLines(counts, file.path(out_dir, "counts.txt"))

allow <- utils::read.delim(file.path("tests", "names-allowlist.tsv"), colClasses = "character")
allowed <- vapply(seq_len(nrow(res)), function(i)
  any(allow$file == res$file[i] & allow$name %in% c("*", res$name[i])), logical(1))
res$allowed <- allowed
write.table(res, file.path(out_dir, "names.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
bad <- res[res$status %in% c("missing", "superseded", "internal") & !res$allowed, ]
summ <- c(
  sprintf("Files scanned: %d R, %d Markdown", length(r_files), length(md_files)),
  sprintf("Name uses: %d (%s)", nrow(res),
          paste(names(table(res$status)), table(res$status), sep = " ", collapse = ", ")),
  sprintf("Allowed by tests/names-allowlist.tsv: %d", sum(res$allowed & res$status != "current")),
  sprintf("Result: %s", if (nrow(bad)) "REVIEW" else "PASS"),
  if (nrow(bad)) sprintf("  %s  %s  %s", bad$status, bad$file, bad$name)
)
writeLines(summ, file.path(out_dir, "summary.txt"))
cat(summ, sep = "\n")
quit(status = if (nrow(bad)) 1 else 0, save = "no")
