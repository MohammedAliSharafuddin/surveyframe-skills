# scripts/search_openalex.R: search one OpenAlex results page and save candidates.
#
# Usage:
#   Rscript scripts/search_openalex.R [--all-access] [--dry-run] "search terms" NEW_OUTPUT_DIR [limit]
#   Rscript scripts/search_openalex.R --help
#
# Requires httr2. Limit defaults to 50 (range 1-100).
# Results come in OpenAlex relevance order, 1 request per search. Never sort a
# search by citation count: in a Colab test that put language-model and air
# pollution papers at the top of an airport service quality search.
# By default only open-access articles are kept, so that candidates can be
# staged as PDFs. --all-access keeps closed-access articles too, which a
# scoping search for scales usually needs. --dry-run prints the request address
# and exits without searching or writing anything.
# Optional: set OPENALEX_API_KEY in the local process environment.
# Writes candidates.tsv and search.tsv. PDF and licence fields are unverified.
# A rate limit (HTTP 429) or a busy server (HTTP 503) is retried up to 4 times,
# waiting as OpenAlex asks. If the search still fails, nothing is written.
# Never replace a failed search with invented records.
# Exit status: 0 candidates saved, 1 no candidates, 2 could not run.

args <- commandArgs(trailingOnly = TRUE)
self_path <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (length(args) == 1L && args[[1L]] %in% c("--help", "-h")) {
  header <- readLines(self_path, warn = FALSE)
  cat(sub("^# ?", "", header[seq_len(which(!startsWith(header, "#"))[1L] - 1L)]),
      sep = "\n")
  quit(status = 0, save = "no")
}
options(error = function() quit(status = 2, save = "no"))

flags <- args[args %in% c("--all-access", "--dry-run")]
args <- args[!args %in% flags]
if (any(startsWith(args, "--"))) {
  stop("Unknown option. See --help.", call. = FALSE)
}
if (!length(args) %in% c(2L, 3L) || !nzchar(trimws(args[[1L]]))) {
  stop("Supply search terms and a new output directory. See --help.", call. = FALSE)
}
query <- trimws(args[[1L]])
output <- args[[2L]]
limit <- if (length(args) == 3L) args[[3L]] else "50"
if (!grepl("^[1-9][0-9]{0,2}$", limit) || as.integer(limit) > 100L) {
  stop("Limit must be an integer from 1 to 100.", call. = FALSE)
}
if (!nzchar(output) || file.exists(output)) {
  stop("Use a new output directory.", call. = FALSE)
}
if (!requireNamespace("httr2", quietly = TRUE)) {
  stop("Install the R package httr2 to use OpenAlex search.", call. = FALSE)
}

filter <- "type:article,is_retracted:false"
if (!"--all-access" %in% flags) filter <- paste0(filter, ",is_oa:true")
request <- httr2::request("https://api.openalex.org/works")
request <- httr2::req_url_query(
  request, search = query, filter = filter,
  per_page = limit, select = "id,doi,title,publication_year,best_oa_location,locations"
)
if ("--dry-run" %in% flags) {
  cat(request$url, "\n", sep = "")
  quit(status = 0, save = "no")
}
key <- Sys.getenv("OPENALEX_API_KEY")
if (nzchar(key)) request <- httr2::req_auth_bearer_token(request, key)
request <- httr2::req_retry(httr2::req_timeout(request, 30), max_tries = 4L)
response <- tryCatch(httr2::req_perform(request), error = function(e) {
  stop("OpenAlex search failed after retries: ", conditionMessage(e),
       "\nNo candidates were written. Try again later, or ask the researcher for sources.",
       call. = FALSE)
})
result <- httr2::resp_body_json(response, check_type = TRUE)
if (!is.list(result$meta) || !is.list(result$results)) {
  stop("Unexpected OpenAlex response.", call. = FALSE)
}

field <- function(record, name) {
  value <- record[[name]]
  if (length(value) == 1L && !is.na(value)) as.character(value) else ""
}

candidates <- data.frame(
  openalex_id = character(), doi = character(), title = character(),
  year = character(), pdf_url = character(), landing_page = character(),
  licence_reported = character(), version_reported = character(),
  screening_status = character()
)
for (work in result$results) {
  locations <- c(list(work$best_oa_location), work$locations)
  cc_pdf <- vapply(locations, function(location) {
    isTRUE(location$is_oa) &&
      grepl("^https://", field(location, "pdf_url")) &&
      grepl("^cc(-by(-nc)?(-nd|-sa)?|0)$", field(location, "license"))
  }, logical(1))
  location <- if (any(cc_pdf)) locations[[which(cc_pdf)[1L]]] else work$best_oa_location
  candidates[nrow(candidates) + 1L, ] <- c(
    field(work, "id"), field(work, "doi"), field(work, "title"),
    field(work, "publication_year"), field(location, "pdf_url"),
    field(location, "landing_page_url"), field(location, "license"),
    field(location, "version"), "unreviewed"
  )
}
candidates <- candidates[!duplicated(candidates$openalex_id), , drop = FALSE]
if (!dir.create(output, recursive = TRUE)) stop("Cannot create output directory.", call. = FALSE)
utils::write.table(candidates, file.path(output, "candidates.tsv"), sep = "\t", row.names = FALSE)
metadata <- data.frame(query, searched_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
                       total_matches = field(result$meta, "count"), candidates_saved = nrow(candidates))
utils::write.table(metadata, file.path(output, "search.tsv"), sep = "\t", row.names = FALSE)
cat(sprintf("Saved %d unreviewed OpenAlex candidates from %s matches. No PDFs downloaded.\n",
            nrow(candidates), field(result$meta, "count")))
cat("Read every title and mark off-topic records before using any of them.\n")
quit(status = as.integer(nrow(candidates) == 0L), save = "no")
