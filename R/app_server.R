build_app_server <- function() {
  function(input, output, session) {
    raw_events <- deduplicate_events(load_events_data())
    source_registry <- load_source_registry()
    selected_value <- function(value, fallback) {
      if (is.null(value) || length(value) == 0 || identical(value, "")) {
        return(fallback)
      }

      value
    }

    shiny::observe({
      default_start <- max(
        min(raw_events$date_start),
        min(Sys.Date(), max(raw_events$date_end))
      )

      shiny::updateSelectInput(
        session = session,
        inputId = "planning_region",
        choices = c("All Latvia", sort(unique(raw_events$planning_region))),
        selected = "All Latvia"
      )

      shiny::updateSelectInput(
        session = session,
        inputId = "category",
        choices = c("All categories", sort(unique(raw_events$category))),
        selected = "All categories"
      )

      shiny::updateDateRangeInput(
        session = session,
        inputId = "date_range",
        start = default_start,
        end = max(raw_events$date_end),
        min = min(raw_events$date_start),
        max = max(raw_events$date_end)
      )
    })

    shiny::observeEvent(input$planning_region, {
      city_data <- raw_events

      if (!is.null(input$planning_region) && !identical(input$planning_region, "All Latvia")) {
        city_data <- city_data[city_data$planning_region == input$planning_region, , drop = FALSE]
      }

      shiny::updateSelectInput(
        session = session,
        inputId = "city",
        choices = c("All cities", sort(unique(city_data$city))),
        selected = "All cities"
      )
    }, ignoreInit = FALSE)

    filtered_events <- shiny::reactive({
      filter_events(
        data = raw_events,
        planning_region = selected_value(input$planning_region, "All Latvia"),
        city = selected_value(input$city, "All cities"),
        category = selected_value(input$category, "All categories"),
        date_range = input$date_range,
        free_only = isTRUE(input$free_only),
        upcoming_only = isTRUE(input$upcoming_only)
      )
    })

    visible_summary <- shiny::reactive({
      summarise_visible_events(filtered_events())
    })

    output$event_count_card <- shiny::renderUI({
      summary_data <- visible_summary()
      build_value_card(
        title = "Visible events",
        value = summary_data$event_count,
        tone = "teal"
      )
    })

    output$next_event_card <- shiny::renderUI({
      summary_data <- visible_summary()
      build_value_card(
        title = "Next event",
        value = summary_data$next_event,
        tone = "coral"
      )
    })

    output$busiest_region_card <- shiny::renderUI({
      summary_data <- visible_summary()
      build_value_card(
        title = "Busiest region",
        value = summary_data$busiest_region,
        tone = "green"
      )
    })

    output$events_map <- leaflet::renderLeaflet({
      events <- filtered_events()
      base_map <- leaflet::leaflet() |>
        leaflet::addProviderTiles(leaflet::providers$CartoDB.Positron) |>
        leaflet::setView(lng = 24.6, lat = 56.9, zoom = 7)

      if (nrow(events) == 0) {
        return(
          base_map |>
            leaflet::addControl(
              html = "<strong>No events match the current filters.</strong>",
              position = "topright"
            )
        )
      }

      palette <- leaflet::colorFactor(
        palette = c("#20639b", "#3caea3", "#f6d55c", "#ed553b", "#8e6c88", "#588157"),
        domain = events$category
      )
      source_markup <- ifelse(
        nzchar(events$source_url),
        sprintf("<a href=\"%s\" target=\"_blank\">Source: %s</a><br/>", events$source_url, events$source_name),
        sprintf("Source: %s<br/>", events$source_name)
      )

      popup_html <- sprintf(
        paste(
          "<strong>%s</strong><br/>",
          "%s<br/>",
          "%s, %s<br/>",
          "Category: %s<br/>",
          "Price: %s<br/>",
          "%s",
          "%s"
        ),
        events$title,
        mapply(format_event_date_range, events$date_start, events$date_end, USE.NAMES = FALSE),
        events$venue,
        events$city,
        events$category,
        mapply(format_event_price, events$price_type, events$price_value, USE.NAMES = FALSE),
        source_markup,
        events$description
      )

      label_text <- if (isTRUE(input$show_labels)) events$title else NULL

      base_map |>
        leaflet::fitBounds(
          lng1 = min(events$lng),
          lat1 = min(events$lat),
          lng2 = max(events$lng),
          lat2 = max(events$lat)
        ) |>
        leaflet::addCircleMarkers(
          data = events,
          lng = ~lng,
          lat = ~lat,
          radius = 8,
          stroke = TRUE,
          weight = 1,
          color = "#ffffff",
          opacity = 1,
          fillOpacity = 0.9,
          fillColor = ~palette(category),
          popup = popup_html,
          label = label_text
        ) |>
        leaflet::addLegend(
          position = "bottomright",
          pal = palette,
          values = events$category,
          title = "Category"
        )
    })

    output$region_plot <- shiny::renderPlot({
      events <- filtered_events()

      if (nrow(events) == 0) {
        plot.new()
        text(0.5, 0.5, "No events to display")
        return(invisible(NULL))
      }

      region_counts <- sort(table(events$planning_region), decreasing = TRUE)
      old_par <- par(no.readonly = TRUE)
      on.exit(par(old_par), add = TRUE)

      par(mar = c(5, 8, 3, 2))
      barplot(
        rev(as.numeric(region_counts)),
        names.arg = rev(names(region_counts)),
        horiz = TRUE,
        col = "#20639b",
        las = 1,
        xlab = "Visible events",
        main = "Where the current results are concentrated"
      )
    })

    output$events_table <- DT::renderDT({
      display_table <- prepare_event_table(filtered_events())

      DT::datatable(
        display_table,
        rownames = FALSE,
        escape = FALSE,
        options = list(
          pageLength = 8,
          autoWidth = TRUE,
          dom = "tip"
        )
      )
    })

    output$source_registry_table <- DT::renderDT({
      registry_table <- source_registry[
        ,
        c("source_name", "source_type", "parser_slug", "active", "status_note")
      ]

      names(registry_table) <- c(
        "Source",
        "Type",
        "Parser slug",
        "Active",
        "Notes"
      )

      DT::datatable(
        registry_table,
        rownames = FALSE,
        options = list(
          pageLength = 5,
          autoWidth = TRUE,
          dom = "tip"
        )
      )
    })
  }
}
