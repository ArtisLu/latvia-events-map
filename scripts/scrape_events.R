project_root <- normalizePath(file.path(getwd()), winslash = "/", mustWork = TRUE)

for (file in list.files(file.path(project_root, "R"), pattern = "\\.[Rr]$", full.names = TRUE)) {
  source(file, encoding = "UTF-8")
}

resolve_source_path <- function(path_value) {
  if (is.na(path_value) || !nzchar(path_value)) {
    return(NA_character_)
  }

  if (grepl("^[A-Za-z]:", path_value) || grepl("^/", path_value)) {
    return(path_value)
  }

  file.path(project_root, path_value)
}

scrape_local_csv_source <- function(source_row) {
  source_path <- resolve_source_path(source_row$local_path)

  if (is.na(source_path) || !file.exists(source_path)) {
    stop("Local source file not found: ", source_row$local_path, call. = FALSE)
  }

  normalize_event_records(
    read.csv(
      source_path,
      stringsAsFactors = FALSE,
      fileEncoding = "UTF-8"
    )
  )
}

scrape_source <- function(source_row) {
  if (!isTRUE(as.logical(source_row$active))) {
    return(empty_event_frame())
  }

  switch(
    source_row$source_type,
    local_csv = scrape_local_csv_source(source_row),
    html = {
      message("Skipping HTML source until a parser is implemented for: ", source_row$source_name)
      empty_event_frame()
    },
    json_api = {
      message("Skipping JSON API source until a parser is implemented for: ", source_row$source_name)
      empty_event_frame()
    },
    rss = {
      message("Skipping RSS source until a parser is implemented for: ", source_row$source_name)
      empty_event_frame()
    },
    stop("Unsupported source type: ", source_row$source_type, call. = FALSE)
  )
}

source_registry <- load_source_registry(file.path(project_root, "data", "source_registry.csv"))
scraped_batches <- lapply(seq_len(nrow(source_registry)), function(i) scrape_source(source_registry[i, ]))

scraped_events <- if (length(scraped_batches) == 0) {
  empty_event_frame()
} else {
  do.call(rbind, scraped_batches)
}

scraped_events <- deduplicate_events(scraped_events)
output_path <- file.path(project_root, "data", "events_latest.csv")
write.csv(scraped_events, output_path, row.names = FALSE, na = "")

message("Wrote ", nrow(scraped_events), " events to ", output_path)

