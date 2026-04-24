empty_event_frame <- function() {
  data.frame(
    event_id = character(),
    title = character(),
    category = character(),
    date_start = as.Date(character()),
    date_end = as.Date(character()),
    venue = character(),
    city = character(),
    planning_region = character(),
    lat = numeric(),
    lng = numeric(),
    price_type = character(),
    price_value = numeric(),
    source_name = character(),
    source_url = character(),
    description = character(),
    stringsAsFactors = FALSE
  )
}

validate_event_columns <- function(data) {
  required_columns <- c(
    "event_id",
    "title",
    "category",
    "date_start",
    "date_end",
    "venue",
    "city",
    "planning_region",
    "lat",
    "lng",
    "price_type",
    "price_value",
    "source_name",
    "source_url",
    "description"
  )

  missing_columns <- setdiff(required_columns, names(data))
  if (length(missing_columns) > 0) {
    stop(
      "Missing required columns: ",
      paste(missing_columns, collapse = ", "),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

validate_source_registry <- function(data) {
  required_columns <- c(
    "source_id",
    "source_name",
    "source_type",
    "listing_url",
    "local_path",
    "parser_slug",
    "active",
    "status_note"
  )

  missing_columns <- setdiff(required_columns, names(data))
  if (length(missing_columns) > 0) {
    stop(
      "Missing required columns: ",
      paste(missing_columns, collapse = ", "),
      call. = FALSE
    )
  }

  invisible(TRUE)
}

normalize_event_records <- function(data) {
  validate_event_columns(data)

  normalized <- data
  normalized$date_start <- as.Date(normalized$date_start)
  normalized$date_end <- as.Date(normalized$date_end)
  normalized$lat <- as.numeric(normalized$lat)
  normalized$lng <- as.numeric(normalized$lng)
  normalized$price_value <- suppressWarnings(as.numeric(normalized$price_value))
  normalized$price_type <- ifelse(
    normalized$price_type %in% c("", NA),
    "Unknown",
    normalized$price_type
  )
  normalized$source_name <- ifelse(
    normalized$source_name %in% c("", NA),
    "Unknown source",
    normalized$source_name
  )
  normalized$source_url <- ifelse(is.na(normalized$source_url), "", normalized$source_url)
  normalized$description <- ifelse(is.na(normalized$description), "", normalized$description)

  normalized
}

build_event_key <- function(data) {
  paste(
    tolower(trimws(data$title)),
    data$date_start,
    tolower(trimws(data$venue)),
    tolower(trimws(data$city)),
    sep = "|"
  )
}

deduplicate_events <- function(data) {
  normalized <- normalize_event_records(data)
  event_key <- build_event_key(normalized)
  deduped <- normalized[!duplicated(event_key), , drop = FALSE]
  deduped[order(deduped$date_start, deduped$city, deduped$title), , drop = FALSE]
}

filter_events <- function(
  data,
  planning_region = "All Latvia",
  city = "All cities",
  category = "All categories",
  date_range = NULL,
  free_only = FALSE,
  upcoming_only = TRUE,
  reference_date = Sys.Date()
) {
  filtered <- normalize_event_records(data)

  if (!identical(planning_region, "All Latvia")) {
    filtered <- filtered[filtered$planning_region == planning_region, , drop = FALSE]
  }

  if (!identical(city, "All cities")) {
    filtered <- filtered[filtered$city == city, , drop = FALSE]
  }

  if (!identical(category, "All categories")) {
    filtered <- filtered[filtered$category == category, , drop = FALSE]
  }

  if (!is.null(date_range) && length(date_range) == 2 && all(!is.na(date_range))) {
    range_start <- as.Date(date_range[1])
    range_end <- as.Date(date_range[2])
    filtered <- filtered[
      filtered$date_end >= range_start & filtered$date_start <= range_end,
      ,
      drop = FALSE
    ]
  }

  if (isTRUE(free_only)) {
    filtered <- filtered[tolower(filtered$price_type) == "free", , drop = FALSE]
  }

  if (isTRUE(upcoming_only)) {
    filtered <- filtered[filtered$date_end >= as.Date(reference_date), , drop = FALSE]
  }

  filtered[order(filtered$date_start, filtered$city, filtered$title), , drop = FALSE]
}

format_event_date_range <- function(date_start, date_end) {
  if (is.na(date_start) || is.na(date_end)) {
    return("Date unavailable")
  }

  if (identical(date_start, date_end)) {
    return(format(date_start, "%d %b %Y"))
  }

  paste(
    format(date_start, "%d %b %Y"),
    format(date_end, "%d %b %Y"),
    sep = " to "
  )
}

format_event_price <- function(price_type, price_value) {
  if (tolower(price_type) == "free") {
    return("Free")
  }

  if (!is.na(price_value)) {
    return(sprintf("EUR %.0f", price_value))
  }

  price_type
}

summarise_visible_events <- function(data) {
  if (nrow(data) == 0) {
    return(list(
      event_count = 0,
      next_event = "No events",
      busiest_region = "No region"
    ))
  }

  region_counts <- sort(table(data$planning_region), decreasing = TRUE)

  list(
    event_count = nrow(data),
    next_event = paste(
      data$title[1],
      format_event_date_range(data$date_start[1], data$date_end[1]),
      sep = "\n"
    ),
    busiest_region = paste(names(region_counts)[1], region_counts[1], sep = "\n")
  )
}

prepare_event_table <- function(data) {
  data <- normalize_event_records(data)

  if (nrow(data) == 0) {
    return(data.frame(
      Date = character(),
      Title = character(),
      Category = character(),
      City = character(),
      Region = character(),
      Venue = character(),
      Price = character(),
      Source = character(),
      stringsAsFactors = FALSE
    ))
  }

  data.frame(
    Date = vapply(data$date_start, format, character(1), format = "%Y-%m-%d"),
    Title = data$title,
    Category = data$category,
    City = data$city,
    Region = data$planning_region,
    Venue = data$venue,
    Price = mapply(format_event_price, data$price_type, data$price_value, USE.NAMES = FALSE),
    Source = ifelse(
      nzchar(data$source_url),
      sprintf("<a href=\"%s\" target=\"_blank\">%s</a>", data$source_url, data$source_name),
      data$source_name
    ),
    stringsAsFactors = FALSE
  )
}
