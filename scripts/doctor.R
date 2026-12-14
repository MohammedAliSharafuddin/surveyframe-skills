# scripts/doctor.R: checks that this computer can run the surveyframe skills, and
# offers to install what is missing. Nothing is installed without a yes.
#
# Usage:
#   Rscript scripts/doctor.R              check, then ask before installing
#   Rscript scripts/doctor.R --check      check only, never install
#   Rscript scripts/doctor.R --yes        check, then install without asking
#   Rscript scripts/doctor.R --help       print this text
#
# Checks: R >= 4.1.0, surveyframe >= 0.4.3, Quarto, lavaan, psych, haven, and,
# when skills/MANIFEST.tsv is present, that the skill files match the release.
# Writes: nothing, apart from packages installed after a yes.
#
# Exit status: 0 ready; 1 not ready (fix the items marked [missing]);
# 2 the check itself failed. Missing optional packages, Quarto, or changed
# skill files are reported as notes and do not fail the check.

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

check_only <- "--check" %in% args
assume_yes <- "--yes" %in% args

min_r <- "4.1.0"
min_surveyframe <- "0.4.3"
optional_pkgs <- c(
  lavaan = "confirmatory factor analysis",
  psych = "exploratory factor analysis and reliability",
  haven = "SPSS, Stata and SAS files"
)
cran <- "https://cloud.r-project.org"

ok <- function(x) cat(sprintf("  [ok]      %s\n", x))
miss <- function(x) cat(sprintf("  [missing] %s\n", x))
note <- function(x) cat(sprintf("  [note]    %s\n", x))

pkg_version <- function(p) {
  if (!requireNamespace(p, quietly = TRUE)) return(NA_character_)
  as.character(utils::packageVersion(p))
}

ask <- function(question) {
  if (assume_yes) return(TRUE)
  if (check_only) return(FALSE)
  cat(question, "[y/N] ")
  answer <- if (interactive()) readline() else readLines(file("stdin"), n = 1)
  length(answer) == 1 && tolower(trimws(answer)) %in% c("y", "yes")
}

cat("surveyframe-skills doctor\n\n")

# 1. R itself. doctor.R cannot install R; it can only say where to get it.
r_now <- paste(R.version$major, R.version$minor, sep = ".")
r_ok <- utils::compareVersion(r_now, min_r) >= 0
if (r_ok) ok(sprintf("R %s", r_now)) else
  miss(sprintf("R %s is older than %s. Install a newer R from %s", r_now, min_r, cran))

# 2. surveyframe
sf_now <- pkg_version("surveyframe")
sf_ok <- !is.na(sf_now) && utils::compareVersion(sf_now, min_surveyframe) >= 0
if (sf_ok) {
  ok(sprintf("surveyframe %s", sf_now))
} else if (is.na(sf_now)) {
  miss(sprintf("surveyframe (need %s or later)", min_surveyframe))
} else {
  miss(sprintf("surveyframe %s is older than %s", sf_now, min_surveyframe))
}

# 3. Quarto, for rendered reports
quarto <- Sys.which("quarto")
quarto_ok <- nzchar(quarto)
if (quarto_ok) {
  qv <- tryCatch(system2(quarto, "--version", stdout = TRUE, stderr = FALSE),
                 error = function(e) "")
  ok(sprintf("Quarto %s", qv[1]))
} else {
  note("Quarto not found. Reports can still be written; rendering to Word, PDF or HTML needs Quarto from https://quarto.org/docs/get-started/")
}

# 4. Optional packages
opt_missing <- character(0)
for (p in names(optional_pkgs)) {
  v <- pkg_version(p)
  if (is.na(v)) {
    opt_missing <- c(opt_missing, p)
    note(sprintf("%s not installed (optional, for %s)", p, optional_pkgs[[p]]))
  } else {
    ok(sprintf("%s %s", p, v))
  }
}

# 5. Skill files against the release manifest, when there is one
manifest <- file.path(dirname(dirname(normalizePath(self_path))), "skills", "MANIFEST.tsv")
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
if (file.exists(manifest) && (exists("sha256sum", envir = asNamespace("tools")) ||
                              requireNamespace("openssl", quietly = TRUE))) {
  m <- utils::read.delim(manifest, colClasses = "character")
  files <- file.path(dirname(manifest), m$path)
  now <- rep("", length(files))
  now[file.exists(files)] <- sha256_files(files[file.exists(files)])
  changed <- m$path[now != m$sha256]
  if (length(changed) == 0L) {
    ok(sprintf("skill files match the release manifest (%d files)", nrow(m)))
  } else {
    note(sprintf("%d skill files differ from the release manifest: %s", length(changed),
                 paste(utils::head(changed, 5), collapse = ", ")))
  }
}

# 6. Offer to install
to_install <- c(if (!sf_ok) "surveyframe", opt_missing)
if (length(to_install) > 0 && r_ok) {
  cat("\n")
  if (.Platform$OS.type == "windows") {
    note("On Windows, the workshop install script install_surveyframe_windows.R sets up Rtools and the packages in one go. Ask the surveyframe maintainer for it if you do not have it.")
  }
  if (ask(sprintf("Install %s from CRAN now?", paste(to_install, collapse = ", ")))) {
    utils::install.packages(to_install, repos = cran)
    sf_now <- pkg_version("surveyframe")
    sf_ok <- !is.na(sf_now) && utils::compareVersion(sf_now, min_surveyframe) >= 0
    if (!sf_ok) {
      note(sprintf(
        "CRAN gave surveyframe %s. If your mirror is behind, run: remotes::install_github(\"MohammedAliSharafuddin/surveyframe@v%s\")",
        ifelse(is.na(sf_now), "nothing", sf_now), min_surveyframe))
    }
  } else if (!check_only) {
    cat("Nothing installed.\n")
  }
}

cat("\n")
ready <- r_ok && sf_ok
if (ready) {
  cat("Ready: the surveyframe skills can run on this computer.\n")
} else {
  cat("Not ready: fix the items marked [missing] above, then run this again.\n")
}
quit(status = if (ready) 0 else 1, save = "no")
