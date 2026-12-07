# Speed Camera Dashboard (R Shiny)

An interactive R Shiny server application for exploring speed camera data from `Speed_Camera.csv`, featuring time-series trend smoothing, top-location rankings, threshold exceedance metrics, and a sortable data preview table.

## Features

* **Reactive Filtering:** Filters records by date range (`input$date_range`) and camera installation year (`input$install_year`), with validation messages when no records match.
* **Time-Series Trend Plot (`trend_plot`):** Plots a selected metric (`input$metric`) over `Date` with a LOESS trend line (`se = FALSE`), optional coloring by `Location` (`input$location`), and a dashed red reference line for `PctHighEndSpeeders` at `input$high_speed_threshold`.
* **Extracted Legend Renderer (`legend`):** Dynamically renders a 2-column location legend using `cowplot::get_plot_component()` and scales plot height based on the number of distinct locations.
* **Top Locations Chart (`location_plot`):** Aggregates mean values by `Location` for the active metric and displays the top 15 locations as a horizontal bar chart.
* **Threshold Exceedance Summary (`above_threshold_count`):** Computes how many non-missing `PctHighEndSpeeders` records exceed `input$high_speed_threshold`, formatted as count, total, and percentage.
* **Filtered Data Table (`filtered_table`):** Drops `X` and `Y` coordinate columns, sorts by `input$sort` (ascending when `input$desc` is `TRUE`, descending when `FALSE`), and displays the top 100 rows.

## Project Structure

```text
.
├── server.R           # Shiny server logic, reactive filters, plots, table, and summary text
├── ui.R               # Shiny UI definition (expected alongside server.R)
├── About.R            # HTML for the about page 
└── Speed_Camera.csv   # Input dataset with Date, Camera_Install_Year, Location, X, Y, and speed metrics
```

## Prerequisites & Setup

1. **Install R packages:**
   Ensure the required packages are installed:
   ```r
   install.packages(c("shiny", "dplyr", "ggplot2", "lubridate", "cowplot"))
   ```
2. **Prepare data & UI:**
   Place `Speed_Camera.csv` in the app working directory and ensure your UI defines the expected inputs and outputs (`date_range`, `install_year`, `metric`, `location`, `legend`, `high_speed_threshold`, `sort`, `desc`, `trend_plot`, `location_plot`, `filtered_table`, and `above_threshold_count`).
3. **Run the application:**
   Open `server.R` in RStudio and click **Run App**, or run from R:
   ```r
   shiny::runApp()
   ```

## Data Cleaning & Metric Notes

* **Zero-to-NA Conversions:** `Pct85th` and `PctHighEndSpeeders` convert `0` values to `NA` via `na_if(..., 0)` during ingestion.
* **Sort Order Flag:** In `filtered_table`, `if (input$desc)` currently sorts ascending (`arrange(...)`) while the `else` branch sorts descending (`arrange(desc(...))`)—verify your UI control label matches the intended sort direction.
* **Legend Extraction:** `renderPlot` for `legend` uses `cowplot::get_plot_component(..., "guide-box-top", return_all = TRUE)` and includes a commented fallback (`cowplot::get_legend`) for older `cowplot` versions.
