resolve_events_path <- function() {
  latest_path <- file.path("data", "events_latest.csv")
  sample_path <- file.path("data", "sample_events.csv")

  if (file.exists(latest_path)) {
    return(latest_path)
  }

  sample_path
}

load_events_data <- function(path = resolve_events_path()) {
  if (!file.exists(path)) {
    stop("Could not find the events data file: ", path, call. = FALSE)
  }

  data <- read.csv(
    path,
    stringsAsFactors = FALSE,
    fileEncoding = "UTF-8"
  )

  normalize_event_records(data)
}

load_source_registry <- function(path = file.path("data", "source_registry.csv")) {
  if (!file.exists(path)) {
    stop("Could not find the source registry file: ", path, call. = FALSE)
  }

  registry <- read.csv(
    path,
    stringsAsFactors = FALSE,
    fileEncoding = "UTF-8"
  )

  validate_source_registry(registry)
  registry
}

