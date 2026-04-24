# Latvia Events Map

`Latvia Events Map` is a standalone R Shiny project for exploring upcoming events across Latvia on an interactive map.

It is designed as a stronger data product than the scoring prototype because the real value sits in the data pipeline:

- collect events from curated sources
- normalize dates, locations, and categories
- deduplicate repeated listings
- geocode venues for map display
- let users filter by region, city, category, and date

## What is included now

- a separate Shiny app scaffold
- sample Latvia event data for interface development
- an interactive map with hover popups and event filters
- a source registry for future scrapers
- a first scrape script that can already ingest seeded local sources
- helper functions and tests for filtering and deduplication

## Product direction

The long-term version should support:

1. Region or municipality selection on the map
2. Upcoming event discovery by date and category
3. Source attribution for each listing
4. Automatic refresh from organizer pages and event portals
5. Deduplication when the same event appears on multiple sites

## Current architecture

- [app.R](<C:/Users/MF/Documents/New project/latvia-events-map/app.R>)
- [R/app_data.R](<C:/Users/MF/Documents/New project/latvia-events-map/R/app_data.R>)
- [R/event_helpers.R](<C:/Users/MF/Documents/New project/latvia-events-map/R/event_helpers.R>)
- [R/app_ui.R](<C:/Users/MF/Documents/New project/latvia-events-map/R/app_ui.R>)
- [R/app_server.R](<C:/Users/MF/Documents/New project/latvia-events-map/R/app_server.R>)
- [data/sample_events.csv](<C:/Users/MF/Documents/New project/latvia-events-map/data/sample_events.csv>)
- [data/source_registry.csv](<C:/Users/MF/Documents/New project/latvia-events-map/data/source_registry.csv>)
- [scripts/scrape_events.R](<C:/Users/MF/Documents/New project/latvia-events-map/scripts/scrape_events.R>)
- [tests/testthat/test-event_helpers.R](<C:/Users/MF/Documents/New project/latvia-events-map/tests/testthat/test-event_helpers.R>)

## Data flow

The app reads event data from:

1. `data/events_latest.csv` if a scrape has already been run
2. otherwise `data/sample_events.csv`

That means you can develop the user interface now and swap in refreshed data later without changing the app code.

## Run locally

```powershell
& "C:\Program Files\R\R-4.1.1\bin\Rscript.exe" scripts/install_packages.R
& "C:\Program Files\R\R-4.1.1\bin\Rscript.exe" -e "shiny::runApp('.', launch.browser = TRUE)"
```

## Refresh the event dataset

```powershell
& "C:\Program Files\R\R-4.1.1\bin\Rscript.exe" scripts/scrape_events.R
```

Right now the scraper pipeline only implements `local_csv` sources, which keeps the project runnable offline while the real internet scrapers are added source by source.

## Run tests

```powershell
& "C:\Program Files\R\R-4.1.1\bin\Rscript.exe" tests/testthat.R
```

## Best next steps

1. Add Latvia region polygons and click-to-filter map behavior
2. Implement the first real HTML scraper for a trusted event source
3. Add venue geocoding for events that only provide addresses
4. Persist results in SQLite instead of CSV once the feed grows
5. Add a scrape log and source health checks
