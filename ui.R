source("about.R", local = TRUE)

fluidPage(
  # A little plain CSS (no extra packages). Delete this block to go back to the default look.
  tags$head(tags$style(HTML("
    body          { background-color: #f5f7fa; font-size: 15px; line-height: 1.6; color: #222; }
    h2            { color: #1f3b57; font-weight: 600; margin-bottom: 20px; }
    .well         { background-color: #ffffff; border: 1px solid #dde3ea; border-radius: 8px;
                    box-shadow: none; }
    .tab-content  { background-color: #ffffff; border: 1px solid #dde3ea; border-top: none;
                    border-radius: 0 0 8px 8px; padding: 10px 20px 20px 20px; }
    .nav-tabs > li > a { color: #1f3b57; }
    .nav-tabs > li.active > a,
    .nav-tabs > li.active > a:focus,
    .nav-tabs > li.active > a:hover { font-weight: 600; }
    pre           { background-color: #f8f9fb; font-size: 13px; }
  "))),

  titlePanel("What Is the Efficacy of Ottawa's Speed Cameras?"),

  sidebarLayout(

    sidebarPanel(

      conditionalPanel(
        condition = "input.tab != 'About'",

        radioButtons("metric", "Measurement:",
                     choices = metric_choices, selected = "AvgSpeed"),

        selectInput("sites", "Camera locations:",
                    choices = site_choices, selected = site_choices,
                    multiple = TRUE),

        sliderInput("years", "Years:",
                    min = min(speed$year), max = max(speed$year),
                    value = c(min(speed$year), max(speed$year)),
                    step = 1, sep = ""),

        conditionalPanel(
          condition = "input.metric == 'AvgSpeed' || input.metric == 'Pct85th'",
          numericInput("limit", "Draw a speed limit line at (km/h):",
                       value = 40, min = 20, max = 80, step = 10)
        )
      ),

      conditionalPanel(
        condition = "input.tab == 'time'",
        hr(),
        checkboxInput("smooth", strong("Add a LOESS trend line?"), FALSE),
        conditionalPanel(
          condition = "input.smooth == true",
          sliderInput("span", "LOESS span (bigger = smoother):",
                      min = 0.1, max = 1, value = 0.3, step = 0.05)
        )
      ),

      conditionalPanel(
        condition = "input.tab == 'camera'",
        hr(),
        radioButtons("plot_type", "Plot type:",
                     choices = c("Boxplot" = "box", "Histogram" = "hist"),
                     inline = TRUE),
        conditionalPanel(
          condition = "input.plot_type == 'hist'",
          sliderInput("bins", "Number of bins:", min = 5, max = 50, value = 20)
        ),
        checkboxInput("show_test", strong("Show the Welch t-test?"), TRUE),
        conditionalPanel(
          condition = "input.show_test == true",
          radioButtons("conf", "Confidence level:",
                       choices = c("90%" = 0.90, "95%" = 0.95, "99%" = 0.99),
                       selected = 0.95, inline = TRUE)
        )
      ),

      conditionalPanel(
        condition = "input.tab == 'About'",
        p("Pick another tab to see the controls.")
      )
    ),

    mainPanel(
      tabsetPanel(
        id = "tab", type = "tabs",

        tabPanel(
          "The story", value = "story",
          br(),
          p("In July 2020 the City of Ottawa switched on automated speed enforcement cameras for the first time",
            "at eight separate locations. A camera photographs any vehicle over the limit ",
            "and the owner gets ticketed accordingly. This was fully automated: no officer had to be on site",
            "or manually confirm the ticket."),
          p("Why does a few km/h matter? Stopping distance grows with the square of speed, ",
            "and a pedestrian's severity of injury when hit rises steeply between 30 and 50 km/h. ",
            "Small drops in average speed near schools can prevent serious injuries."),
          p("In November 2025 the cameras were switched off after the Province of Ontario ended municipal photo radar. ",
            "That turns this data into an experiment: we can see the difference in trends of speed ",
            strong("before"), " the cameras were installed, ", strong("while they were running"), " and ",
            strong("after they were removed"), "."),
          plotOutput("story_plot", height = "420px"),
          uiOutput("story_text"),
          p(em("Each thin line is one camera location (its average for each period). ",
               "The thick black line is the average across the selected locations. ",
               "Note that there is only one 'before' month per location."))
        ),

        tabPanel(
          "Over time", value = "time",
          br(),
          p("Every month at every location. The dashed lines mark when the cameras were switched on (July 2020) ",
            "and switched off (November 2025)."),
          plotOutput("time_plot", height = "480px")
        ),

        tabPanel(
          "Camera on vs off", value = "camera",
          br(),
          plotOutput("camera_plot", height = "420px"),
          conditionalPanel(
            condition = "input.show_test == true",
            h4("Welch two-sample t-test"),
            p("H0: the mean is the same with the camera on and off. HA: the means differ."),
            verbatimTextOutput("ttest"),
            uiOutput("ttest_text")
          )
        ),

        tabPanel(
          "Data", value = "data",
          br(),
          p("The cleaned rows behind the plots, filtered by the locations and years on the left."),
          DTOutput("table")
        ),

        about_tab
      )
    )
  )
)
