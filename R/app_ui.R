build_value_card <- function(title, value, tone = "teal") {
  shiny::div(
    class = paste("value-card", paste0("tone-", tone)),
    shiny::div(class = "value-card-title", title),
    shiny::div(class = "value-card-value", value)
  )
}

build_app_ui <- function() {
  shiny::fluidPage(
    shiny::tags$head(
      shiny::tags$style(
        shiny::HTML(
          "
          body {
            background:
              radial-gradient(circle at top left, rgba(244, 162, 97, 0.16), transparent 28%),
              linear-gradient(180deg, #f7f4ea 0%, #eef2f5 100%);
            color: #1f2933;
            font-family: 'Segoe UI', Tahoma, sans-serif;
          }
          .app-shell {
            max-width: 1320px;
            margin: 0 auto;
          }
          .hero {
            background: linear-gradient(135deg, #173f5f 0%, #20639b 45%, #3caea3 100%);
            border-radius: 20px;
            color: #ffffff;
            margin: 18px 0 22px 0;
            padding: 26px 30px;
            box-shadow: 0 20px 42px rgba(23, 63, 95, 0.22);
          }
          .hero h1 {
            font-size: 31px;
            font-weight: 700;
            margin: 0 0 10px 0;
          }
          .hero p {
            font-size: 15px;
            line-height: 1.65;
            margin: 0;
            max-width: 920px;
          }
          .panel-soft {
            background: rgba(255, 255, 255, 0.92);
            border: 1px solid rgba(23, 63, 95, 0.08);
            border-radius: 18px;
            box-shadow: 0 14px 32px rgba(31, 41, 51, 0.08);
            margin-bottom: 18px;
            padding: 18px;
          }
          .sidebar-title,
          .section-title {
            color: #173f5f;
            font-size: 17px;
            font-weight: 700;
            margin: 0 0 12px 0;
          }
          .helper-chip {
            background: #edf7f6;
            border-left: 4px solid #3caea3;
            border-radius: 12px;
            color: #173f5f;
            font-size: 13px;
            line-height: 1.5;
            margin-bottom: 14px;
            padding: 12px 14px;
          }
          .value-card {
            border-radius: 18px;
            color: #ffffff;
            margin-bottom: 15px;
            min-height: 114px;
            padding: 18px;
            box-shadow: 0 14px 24px rgba(31, 41, 51, 0.14);
          }
          .value-card-title {
            font-size: 12px;
            letter-spacing: 0.05em;
            opacity: 0.92;
            text-transform: uppercase;
          }
          .value-card-value {
            font-size: 25px;
            font-weight: 700;
            line-height: 1.25;
            margin-top: 10px;
            white-space: pre-line;
          }
          .tone-teal {
            background: linear-gradient(135deg, #173f5f 0%, #20639b 100%);
          }
          .tone-coral {
            background: linear-gradient(135deg, #d1495b 0%, #f08a5d 100%);
          }
          .tone-green {
            background: linear-gradient(135deg, #1f6f5f 0%, #4caf50 100%);
          }
          .callout-box {
            background: #f9fbfc;
            border-radius: 14px;
            padding: 16px;
          }
          .stack-note {
            color: #52606d;
            font-size: 13px;
            line-height: 1.6;
            margin-top: 10px;
          }
          "
        )
      )
    ),
    shiny::div(
      class = "app-shell",
      shiny::div(
        class = "hero",
        shiny::h1("Latvia Events Map"),
        shiny::p(
          paste(
            "Explore upcoming events across Latvia by region, city, and category.",
            "This first version is built to prove the product shape: an interactive discovery map",
            "for local events backed by a scraper-friendly data pipeline that can grow source by source."
          )
        )
      ),
      shiny::sidebarLayout(
        shiny::sidebarPanel(
          width = 4,
          shiny::div(
            class = "panel-soft",
            shiny::div(class = "sidebar-title", "Event Filters"),
            shiny::div(
              class = "helper-chip",
              "Use the filters to narrow the map to the regions and event types people care about most."
            ),
            shiny::selectInput(
              inputId = "planning_region",
              label = "Planning region",
              choices = "All Latvia",
              selected = "All Latvia"
            ),
            shiny::selectInput(
              inputId = "city",
              label = "City",
              choices = "All cities",
              selected = "All cities"
            ),
            shiny::selectInput(
              inputId = "category",
              label = "Category",
              choices = "All categories",
              selected = "All categories"
            ),
            shiny::dateRangeInput(
              inputId = "date_range",
              label = "Date range"
            ),
            shiny::checkboxInput(
              inputId = "free_only",
              label = "Only show free events",
              value = FALSE
            ),
            shiny::checkboxInput(
              inputId = "upcoming_only",
              label = "Hide already finished events",
              value = TRUE
            ),
            shiny::checkboxInput(
              inputId = "show_labels",
              label = "Show event titles on the map",
              value = FALSE
            )
          ),
          shiny::div(
            class = "panel-soft",
            shiny::div(class = "sidebar-title", "Scraper Intent"),
            shiny::tags$p(
              "This project is structured so the user-facing app can stay stable while the backend evolves",
              "from sample data into a scheduled Latvia events collector."
            ),
            shiny::tags$p(
              "The first implemented source type is a local seed feed. HTML, RSS, and JSON source hooks are",
              "registered in the source registry and ready for source-specific parsers."
            )
          )
        ),
        shiny::mainPanel(
          width = 8,
          shiny::fluidRow(
            shiny::column(4, shiny::uiOutput("event_count_card")),
            shiny::column(4, shiny::uiOutput("next_event_card")),
            shiny::column(4, shiny::uiOutput("busiest_region_card"))
          ),
          shiny::tabsetPanel(
            id = "main_tabs",
            shiny::tabPanel(
              "Map",
              shiny::div(
                class = "panel-soft",
                shiny::div(class = "section-title", "Upcoming event map"),
                leaflet::leafletOutput("events_map", height = "560px"),
                shiny::div(
                  class = "stack-note",
                  "Marker color shows category. Popups combine event details with source attribution."
                )
              )
            ),
            shiny::tabPanel(
              "Agenda",
              shiny::div(
                class = "panel-soft",
                shiny::div(class = "section-title", "Visible events by region"),
                shiny::plotOutput("region_plot", height = "260px")
              ),
              shiny::div(
                class = "panel-soft",
                shiny::div(class = "section-title", "Event list"),
                DT::DTOutput("events_table")
              )
            ),
            shiny::tabPanel(
              "Pipeline",
              shiny::div(
                class = "panel-soft callout-box",
                shiny::div(class = "section-title", "Scraper-ready pipeline"),
                shiny::tags$p(
                  "The pipeline separates source discovery, parser logic, normalization, and deduplication.",
                  "That makes it easier to add real event websites one at a time without rewriting the app."
                ),
                shiny::tags$p(
                  "A production version should also track scrape timestamps, parser health, and geocoding quality."
                )
              ),
              shiny::div(
                class = "panel-soft",
                shiny::div(class = "section-title", "Registered sources"),
                DT::DTOutput("source_registry_table")
              )
            )
          )
        )
      )
    )
  )
}
