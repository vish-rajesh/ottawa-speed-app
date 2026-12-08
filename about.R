# about.R
# Defines the About tab. ui.R reads this file with source().
# >>> Replace everything in [square brackets] with your own details. <<<

about_tab <- tabPanel(
  "About", value = "About",
  br(),
  h3("About this app"),
  p("This app explores one question: ",
    strong("do automated speed enforcement (ASE) cameras actually slow drivers down in Ottawa, and what happens when they are taken away?"),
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
    tags$li("Dates are stored as days since 1970-01-01, so they were converted with ", code("as.Date()"), "."),
    tags$li("14 rows were dropped: 13 months where a camera recorded nothing (all values 0) and one row where the values were shifted into the wrong columns."),
    tags$li("Site codes (E001 to E008) and road names were pulled out of the location text with regular expressions (stringr).")
  ),

  h4("About me"),
  p("[Your name]. [Program, e.g. 3rd-year Statistics / Data Science] at Carleton University. ",
    "I built this app for DATA 2500 (Fall 2026). [One sentence about why this topic interests you, e.g. I walk past one of these cameras every day.]"),
  p("Contact / portfolio: [your GitHub or LinkedIn link]"),

  h4("Tools"),
  p("Built in R with shiny, DBI, RSQLite, dplyr, stringr, lubridate, ggplot2 and DT. Hosted on shinyapps.io."),
  p(em(data_source))
)
