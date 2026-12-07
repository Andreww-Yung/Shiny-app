# This is the server logic of a Shiny web application. You can run the
# application by clicking 'Run App' above.
#
# Find out more about building applications with Shiny here:
#
#    https://shiny.posit.co/
#

library(shiny)
library(dplyr)
library(ggplot2)
library(lubridate)

speed_data <- read.csv("Speed_Camera.csv", stringsAsFactors = FALSE) |>
  mutate(
    Date = ymd(Date),
    Camera_Install_Year = as.integer(Camera_Install_Year),
    AvgSpeed = suppressWarnings(as.numeric(AvgSpeed)),
    Pct85th = suppressWarnings(as.numeric(Pct85th)),
    Pct85th = na_if(Pct85th, 0),
    PctCompliance = suppressWarnings(as.numeric(PctCompliance)),
    PctHighEndSpeeders = suppressWarnings(as.numeric(PctHighEndSpeeders)),
    PctHighEndSpeeders = na_if(PctHighEndSpeeders, 0)
  )

function(input, output, session) {
  
  filtered_data <- reactive({
    req(input$date_range, input$install_year)
    
    speed_data |>
      filter(
        !is.na(Date),
        Date >= input$date_range[1],
        Date <= input$date_range[2],
        Camera_Install_Year >= input$install_year[1],
        Camera_Install_Year <= input$install_year[2]
      )
  })
  
  plot_df <- reactive({
    req(input$metric)
    df <- filtered_data() |>
      dplyr::filter(!is.na(.data[[input$metric]]))
    validate(need(nrow(df) > 0, "No records match the selected filters."))
    df
  })
  
  output$trend_plot <- renderPlot({
    df <- plot_df()
    
    if (isTRUE(input$location)) {
      p <- ggplot(df, aes(x = Date, y = .data[[input$metric]], color = Location)) +
        geom_point(alpha = 0.5) +
        geom_smooth(aes(group = 1), method = "loess", se = FALSE) +
        labs(
          title = paste("Trend of", input$metric, "Over Time"),
          x = "Date",
          y = input$metric
        ) +
        theme_minimal() +
        theme(legend.position = "none")
    } else {
      p <- ggplot(df, aes(x = Date, y = .data[[input$metric]])) +
        geom_point(alpha = 0.5, color = "black") +
        geom_smooth(method = "loess", se = FALSE) +
        labs(
          title = paste("Trend of", input$metric, "Over Time"),
          x = "Date",
          y = input$metric
        ) +
        theme_minimal()
    }
    
    if (input$metric == "PctHighEndSpeeders" && !is.null(input$high_speed_threshold)) {
      p <- p + geom_hline(
        yintercept = input$high_speed_threshold,
        linetype = "dashed",
        color = "red"
      )
    }
    
    p
  })
  
  output$legend <- renderPlot({
    req(isTRUE(input$location), isTRUE(input$legend))
    df <- plot_df()
    
    p_leg <- ggplot(df, aes(x = Date, y = .data[[input$metric]], color = Location)) +
      geom_point() +
      guides(color = guide_legend(ncol = 2, override.aes = list(alpha = 1, size = 3))) +
      theme_minimal() +
      theme(
        legend.position = "top",
        legend.title = element_text(face = "bold"),
        legend.text = element_text(size = 8)
      )
    
    leg <- cowplot::get_plot_component(p_leg, "guide-box-top", return_all = TRUE)
    # Fallback if using older cowplot: leg <- cowplot::get_legend(p_leg)
    validate(need(!is.null(leg), "Legend could not be extracted."))
    
    grid::grid.newpage()
    grid::grid.draw(leg)
  }, height = function() {
    # Scale box height roughly with number of locations shown (2 columns)
    n_loc <- dplyr::n_distinct(plot_df()$Location)
    max(80, ceiling(n_loc / 2) * 22 + 30)
  })
  
  output$location_plot <- renderPlot({
    df_loc <- filtered_data() |>
      filter(!is.na(.data[[input$metric]])) |>
      group_by(Location) |>
      summarise(
        mean_val = mean(.data[[input$metric]], na.rm = TRUE),
        n_obs = n(),
        .groups = "drop"
      ) |>
      slice_max(order_by = mean_val, n = 15, with_ties = FALSE)
    
    validate(need(nrow(df_loc) > 0, "No locations meet the minimum record count."))
    
    ggplot(df_loc, aes(x = reorder(Location, mean_val), y = mean_val)) +
      geom_col(fill = "lightblue") +
      coord_flip() +
      labs(
        title = paste("Top Locations by Mean", input$metric),
        x = "Location",
        y = paste("Mean", input$metric)
      ) +
      theme_minimal()
  })
  
  output$filtered_table <- renderTable({
    df <- filtered_data()
    df[, c("X", "Y")] <- list(NULL)
      
    validate(need(nrow(df) > 0, "No records match the selected filters."))
    
    if(input$desc){
      df |>
        mutate(Date = as.character(Date)) |>
        arrange(.data[[input$sort]]) |>
        head(100)
    } else {
      df |>
        mutate(Date = as.character(Date)) |>
        arrange(desc(.data[[input$sort]])) |>
        head(100)
    }
  })
  
  output$above_threshold_count <- renderText({
    req(input$high_speed_threshold)
    
    vals <- suppressWarnings(as.numeric(filtered_data()$PctHighEndSpeeders))
    n_above <- sum(vals > input$high_speed_threshold, na.rm = TRUE)
    n_total <- sum(!is.na(vals))
    average <- n_above/n_total*100
    
    sprintf("%d of %d records (%.1f%%)", n_above, n_total, average)
  })
}