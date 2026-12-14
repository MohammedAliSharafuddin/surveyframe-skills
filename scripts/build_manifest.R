# scripts/build_manifest.R: writes skills/MANIFEST.tsv, the path, size in bytes and
# SHA-256 digest of every file under skills/, or checks the files against it.
#
# Maintainer script for this repository. A study never needs to run it.
#
# Usage (from the repo root):
#   Rscript scripts/build_manifest.R           write skills/MANIFEST.tsv
#   Rscript scripts/build_manifest.R --check   compare the files with it
#   Rscript scripts/build_manifest.R --help
#
# Run it before each release commit; CI and doctor.R use --check.
# Writes: skills/MANIFEST.tsv (not in --check mode).
#
# Exit status: 0 written, or every file matches; 1 --check found files that
# were changed, added or removed; 2 could not run (not at the repo root,
# no manifest to check, or R older than 4.5.0 without the openssl package).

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

root <- "skills"
manifest <- file.path(root, "MANIFEST.tsv")
if (!dir.exists(root)) stop("Run this from the repo root.", call. = FALSE)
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

paths <- sort(list.files(root, recursive = TRUE, all.files = TRUE))
paths <- paths[!paths %in% c("MANIFEST.tsv") & basename(paths) != ".gitkeep"]
full <- file.path(root, paths)
current <- data.frame(path = paths, bytes = as.character(file.size(full)),
                      sha256 = sha256_files(full), stringsAsFactors = FALSE)

if ("--check" %in% args) {
  if (!file.exists(manifest)) stop("No skills/MANIFEST.tsv to check against.", call. = FALSE)
  saved <- utils::read.delim(manifest, colClasses = "character")
  both <- merge(saved, current, by = "path", all = TRUE, suffixes = c(".saved", ".now"))
  status <- ifelse(is.na(both$sha256.now), "removed",
            ifelse(is.na(both$sha256.saved), "added",
            ifelse(both$sha256.saved != both$sha256.now, "changed", "ok")))
  bad <- both$path[status != "ok"]
  if (length(bad)) {
    cat(sprintf("%s\t%s\n", status[status != "ok"], bad), sep = "")
    cat(sprintf("%d of %d files differ from the manifest.\n", length(bad), nrow(both)))
    quit(status = 1L, save = "no")
  }
  cat(sprintf("All %d skill files match the manifest.\n", nrow(both)))
  quit(status = 0L, save = "no")
}

utils::write.table(current, manifest, sep = "\t", row.names = FALSE, quote = FALSE)
cat(sprintf("Wrote %s: %d files.\n", manifest, nrow(current)))
