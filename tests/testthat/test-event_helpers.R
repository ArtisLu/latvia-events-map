source(file.path("..", "..", "R", "event_helpers.R"), encoding = "UTF-8")

test_that("normalize_event_records coerces dates and numeric values", {
  sample_data <- data.frame(
    event_id = "evt1",
    title = "Sample event",
    category = "Concert",
    date_start = "2026-05-01",
    date_end = "2026-05-01",
    venue = "Hall",
    city = "Riga",
    planning_region = "Riga",
    lat = "56.95",
    lng = "24.10",
    price_type = "Paid",
    price_value = "22",
    source_name = "Feed",
    source_url = "https://example.com",
    description = "Demo",
    stringsAsFactors = FALSE
  )

  normalized <- normalize_event_records(sample_data)

  expect_s3_class(normalized$date_start, "Date")
  expect_equal(normalized$price_value, 22)
  expect_equal(normalized$lat, 56.95)
})

test_that("deduplicate_events removes repeated listings with the same title date and venue", {
  sample_data <- data.frame(
    event_id = c("evt1", "evt2"),
    title = c("Riga Jazz Night", "Riga Jazz Night"),
    category = c("Concert", "Concert"),
    date_start = c("2026-05-02", "2026-05-02"),
    date_end = c("2026-05-02", "2026-05-02"),
    venue = c("Palladium", "Palladium"),
    city = c("Riga", "Riga"),
    planning_region = c("Riga", "Riga"),
    lat = c(56.95, 56.95),
    lng = c(24.12, 24.12),
    price_type = c("Paid", "Paid"),
    price_value = c(24, 24),
    source_name = c("Feed A", "Feed B"),
    source_url = c("https://example.com/a", "https://example.com/b"),
    description = c("Demo", "Demo"),
    stringsAsFactors = FALSE
  )

  deduped <- deduplicate_events(sample_data)

  expect_equal(nrow(deduped), 1)
})

test_that("filter_events respects region category date and free filters", {
  sample_data <- data.frame(
    event_id = c("evt1", "evt2", "evt3"),
    title = c("A", "B", "C"),
    category = c("Concert", "Market", "Concert"),
    date_start = c("2026-05-01", "2026-05-10", "2026-06-01"),
    date_end = c("2026-05-01", "2026-05-10", "2026-06-01"),
    venue = c("Hall", "Square", "Stage"),
    city = c("Riga", "Cesis", "Riga"),
    planning_region = c("Riga", "Vidzeme", "Riga"),
    lat = c(56.95, 57.31, 56.96),
    lng = c(24.10, 25.27, 24.11),
    price_type = c("Free", "Free", "Paid"),
    price_value = c(NA, NA, 20),
    source_name = c("Feed", "Feed", "Feed"),
    source_url = c("", "", ""),
    description = c("", "", ""),
    stringsAsFactors = FALSE
  )

  filtered <- filter_events(
    data = sample_data,
    planning_region = "Riga",
    category = "Concert",
    date_range = as.Date(c("2026-04-30", "2026-05-31")),
    free_only = TRUE,
    upcoming_only = TRUE,
    reference_date = as.Date("2026-04-24")
  )

  expect_equal(nrow(filtered), 1)
  expect_equal(filtered$title, "A")
})

test_that("prepare_event_table formats links and prices for display", {
  sample_data <- data.frame(
    event_id = "evt1",
    title = "A",
    category = "Concert",
    date_start = "2026-05-01",
    date_end = "2026-05-01",
    venue = "Hall",
    city = "Riga",
    planning_region = "Riga",
    lat = 56.95,
    lng = 24.10,
    price_type = "Free",
    price_value = NA,
    source_name = "Feed",
    source_url = "https://example.com",
    description = "",
    stringsAsFactors = FALSE
  )

  table_data <- prepare_event_table(sample_data)

  expect_equal(table_data$Price, "Free")
  expect_match(table_data$Source, "href=")
})
