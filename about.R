about_tab <- tabPanel(
  "About", value = "About",
  br(),
  h3("About this app"),
  p("This app explores one question: ",
    strong("what was the effect of automated speed enforcement (ASE) cameras and do they actually slow drivers down in Ottawa?"),
    "It uses monthly measurements from the City of Ottawa's first eight speed cameras, which were placed in community safety zones (mostly near schools) and switched on in July 2020."),
  p("Each row of the data is one month at one camera location. For that month the City reports the average speed of drivers, ",
    "the 85th percentile speed (85% of drivers were at or below this speed), the percentage of drivers who complied with the speed limit, ",
    "and the percentage of 'high-end' speeders who were far above the limit. The data covers one month before each camera was installed (2018-2019), ",
    "more than five years with the camera running, and the months after the cameras were switched off in November 2025."),

  h4("How to use it"),
  tags$ul(
    tags$li(strong("The story:"), " the big picture. Compare before, during and after the cameras."),
    tags$li(strong("Over time:"), " follow each location month by month. Tick the trend line box to smooth out the month-to-month noise."),
    tags$li(strong("Camera on vs off:"), " compare the two groups directly and run a Welch two-sample t-test."),
    tags$li(strong("Data:"), " the cleaned rows behind every plot, searchable and sortable.")
  ),
  p("The controls on the left change every plot. The controls you see depend on which tab you're on."),

  h4("How the data was cleaned"),
  tags$ul(
    tags$li("Read the ", code("speed"), " table from the SQLite database with DBI/RSQLite."),
    tags$li("Dates are stored as the number of days since 1970-01-01, so they were converted with ", code("as.Date()"), "."),
    tags$li("14 rows were dropped: 13 months where a camera recorded nothing (all values 0) and one row where the values were shifted into the wrong columns."),
    tags$li("Site codes (E001 to E008) and road names were pulled out of the location text with regex (stringr).")
  ),

  h4("About me"),
  p("My name is Vish Rajesh. I'm a 2nd year Data Science student at Carleton University (as of Dec 2026); ",
    "I built this app during DATA 2500. I chose the Ottawa Speed Compliance dataset, being interested in studying",
    "the trends of average speed in relation to before speed cameras were installed, while they were active, and",
    "after they were taken down."
    ),

  h4("Tools"),
  p("Built in R with shiny, DBI, RSQLite, dplyr, stringr, lubridate, ggplot2 and DT. Hosted on shinyapps.io."),
  p(em(data_source))
)
