install.packages(c("shiny", "DT", "DBI", "RSQLite", "dplyr", "ggplot2",
                   "stringr", "lubridate", "rsconnect"))

shiny::runApp("ottawa-speed-app")

# Connect to shinyapps.io (one time).
#    Log in at https://www.shinyapps.io -> click your name -> Tokens -> Show -> Copy to clipboard,
#    then paste that whole rsconnect::setAccountInfo(...) line into the console and run it.

rsconnect::deployApp(
  appDir   = "ottawa-speed-app",
  appFiles = c("global.R", "ui.R", "server.R", "about.R",
               "OttawaSpeedCompliance.sqlite"),
  appName  = "ottawa-speed-cameras"        
)