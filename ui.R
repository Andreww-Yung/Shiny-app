# This is the user-interface definition of a Shiny web application. You can
# run the application by clicking 'Run App' above.
#
# Find out more about building applications with Shiny here:
#
#    https://shiny.posit.co/
#

library(shiny)

fluidPage(
  
  # Application title
  titlePanel("Ottawa Speed Cameras"),
  
  sidebarLayout(
    conditionalPanel(
      condition = "input.main_tabs == 'Trends & Overview' ||
      input.main_tabs == 'Location Comparison' ||
      input.main_tabs == 'Data Table'",
    
      sidebarPanel(
        conditionalPanel(
          condition = "input.main_tabs == 'Trends & Overview' || 
          input.main_tabs == 'Location Comparison'",
          # 1. selectInput: metric choice
          selectInput(
            inputId = "metric",
            label = "Select Metric:",
            choices = c(
              "Average Speed (km/h)" = "AvgSpeed",
              "85th Percentile Speed" = "Pct85th",
              "Compliance (%)" = "PctCompliance",
              "High-End Speeders (%)" = "PctHighEndSpeeders"
            ),
            selected = "AvgSpeed"
          ),
          
          conditionalPanel(
            condition = "input.metric == 'PctHighEndSpeeders' 
            && input.main_tabs == 'Trends & Overview'",
            numericInput(
              inputId = "high_speed_threshold",
              label = "Threshold Line (%):",
              value = 2.0,
              min = 0,
              max = 100,
              step = 0.1
            ),
            strong("Records Above Threshold"),
            textOutput("above_threshold_count")
          ),
          
          # 2. dateRangeInput: filter by observation date
          dateRangeInput(
            inputId = "date_range",
            label = "Observation Date Range:",
            start = "2020-07-01",
            end = "2025-11-01",
            min = "2020-07-01",
            max = "2025-11-01"
          ),
          
          # 3. sliderInput: filter by camera installation year
          sliderInput(
            inputId = "install_year",
            label = "Camera Install Year:",
            min = 2020,
            max = 2025,
            value = c(2020, 2025),
            sep = ""
          ),
            conditionalPanel(
              condition = "input.main_tabs == 'Trends & Overview'",
              checkboxInput(
                inputId = "location",
                label = "Show locations",
                value = FALSE
              ),
              conditionalPanel(
                condition = "input.location == true",
                checkboxInput(
                  inputId = "legend",
                  label = "Show legend",
                  value = FALSE
                )
              )
            )
        ),
        conditionalPanel(
          condition = "input.main_tabs == 'Data Table'",
          selectInput(
            inputId = "sort",
            label = "Select a way to Sort:",
            choices = c(
              "Average speed" = "AvgSpeed",
              "Camera Install Year" = "Camera_Install_Year",
              "Date" = "Date",
              "85th Percentile" = "Pct85th",
              "Percent Compliance" = "PctCompliance",
              "Percent High End Speeders" = "PctHighEndSpeeders"
            )
          ),
          checkboxInput(
            inputId = "desc",
            label = "Descending",
            value = FALSE
          )
        )
      )
    ),
    
    
    mainPanel(
      tabsetPanel(
        id = "main_tabs",
        
        # Tab 1
        tabPanel(
          title = "Trends & Overview",
          br(),
          plotOutput("trend_plot", height = "420px"),
          br(),
          conditionalPanel(
            condition = "input.location == true && input.legend == true",
            div(
              plotOutput("legend", height = "450px")
            )
          )
        ),
        
        # Tab 2
        tabPanel(
          title = "Location Comparison",
          br(),
          plotOutput("location_plot", height = "450px")
        ),
        
        # Tab 3
        tabPanel(
          title = "Data Table",
          br(),
          tableOutput("filtered_table")
        ),
        tabPanel(
          title = "About",
          source("About.R")$value()
        )
      )
    )
  )
)