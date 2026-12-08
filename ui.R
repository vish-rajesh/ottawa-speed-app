# ui.R
# What the reader sees: a sidebar of inputs and a main panel of tabs.
# Data and choice lists come from global.R; the About tab comes from about.R.

source("about.R", local = TRUE)

fluidPage(
  titlePanel("Do Ottawa's speed cameras slow drivers down?"),

  sidebarLayout(

    # ------------------------------------------------------------------
    sidebarPanel(

      # Shared controls, shown on every tab except About (conditionalPanel #1)
      conditionalPanel(
        condition = "input.tab != 'About'",

        # Input type 1: radioButtons
        radioButtons("metric", "What do you want to measure?",
                     choices = metric_choices, selected = "AvgSpeed"),

        # Input type 2: selectInput (multiple)
        selectInput("sites", "Camera locations:",
                    choices = site_choices, selected = site_choices,
                    multiple = TRUE),

        # Input type 3: dateRangeInput
        dateRangeInput("dates", "Months to include:",
                       start = min(speed$date), end = max(speed$date),
                       min   = min(speed$date), max = max(speed$date),
                       startview = "year"),

        # Input type 4: numericInput. Only makes sense for speeds (conditionalPanel #2)
        conditionalPanel(
          condition = "input.metric == 'AvgSpeed' || input.metric == 'Pct85th'",
          numericInput("limit", "Draw a speed limit line at (km/h):",
                       value = 40, min = 20, max = 80, step = 10)
        )
      ),

      # Controls for the "Over time" tab only
      conditionalPanel(
        condition = "input.tab == 'time'",
        hr(),
        # Input type 5: checkboxInput
        checkboxInput("smooth", strong("Add a LOESS trend line?"), FALSE),
        # Surprise reveal: the span slider appears only after ticking the box
        conditionalPanel(
          condition = "input.smooth == true",
          # Input type 6: sliderInput
          sliderInput("span", "LOESS span (bigger = smoother):",
                      min = 0.1, max = 1, value = 0.3, step = 0.05)
        )
      ),

      # Controls for the "Camera on vs off" tab only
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
        checkboxInput("show_test", strong("Show the Welch t-test?"), TRUE)
      ),

      conditionalPanel(
        condition = "input.tab == 'About'",
        p("Pick another tab to see the controls.")
      )
    ),

    # ------------------------------------------------------------------
    mainPanel(
      tabsetPanel(
        id = "tab", type = "tabs",

        # ---- Tab 1 -----------------------------------------------------
        tabPanel(
          "The story", value = "story",
          br(),
          p("In July 2020 the City of Ottawa switched on its first automated speed enforcement cameras ",
            "at eight locations, most of them next to schools. A camera photographs any vehicle over the limit ",
            "and the owner gets a ticket in the mail. There are no demerit points and no officer on site."),
          p("Why does a few km/h matter? Stopping distance grows with the square of speed, ",
            "and a pedestrian's chance of dying when hit rises steeply between 30 and 50 km/h. ",
            "Small drops in average speed near schools can prevent serious injuries."),
          p("In November 2025 the cameras were switched off after the Province of Ontario ended municipal photo radar. ",
            "That turns this data into a natural experiment: we can compare speeds ",
            strong("before"), " the cameras, ", strong("while they were running"), " and ",
            strong("after they were removed"), "."),
          plotOutput("story_plot", height = "420px"),
          uiOutput("story_text"),
          p(em("Each thin line is one camera location (its average for each period). ",
               "The thick black line is the average across the selected locations. ",
               "Note that there is only one 'before' month per location, so that point is less certain."))
        ),

        # ---- Tab 2 -----------------------------------------------------
        tabPanel(
          "Over time", value = "time",
          br(),
          p("Every month at every location. The dashed lines mark when the cameras were switched on (July 2020) ",
            "and switched off (November 2025)."),
          plotOutput("time_plot", height = "480px"),
          p("Look for three things: the drop right after installation, whether speeds kept falling ",
            "while the cameras ran (drivers learning the cameras were there), and how fast speeds came back after removal. ",
            "Tick the LOESS box to see the trend without the month-to-month noise. A small span follows the data closely; a large span shows only the overall shape.")
        ),

        # ---- Tab 3 -----------------------------------------------------
        tabPanel(
          "Camera on vs off", value = "camera",
          br(),
          p("This groups every month into one of two piles: the camera was on, or the camera was off ",
            "(before installation or after removal). If the cameras work, the 'on' pile should show lower speeds ",
            "and higher compliance."),
          plotOutput("camera_plot", height = "420px"),
          conditionalPanel(
            condition = "input.show_test == true",
            h4("Welch two-sample t-test"),
            p("H0: the mean is the same with the camera on and off. HA: the means differ."),
            verbatimTextOutput("ttest"),
            uiOutput("ttest_text")
          )
        ),

        # ---- Tab 4 -----------------------------------------------------
        tabPanel(
          "Data", value = "data",
          br(),
          p("The cleaned rows behind the plots, filtered by the locations and dates on the left."),
          DTOutput("table")
        ),

        # ---- Tab 5 (from about.R) ----------------------------------------
        about_tab
      )
    )
  )
)
