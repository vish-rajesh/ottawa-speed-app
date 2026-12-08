# deploy.R: run these lines in the R console, ONE AT A TIME. Do not include this file in the upload.

# 1. One-time setup
install.packages(c("shiny", "DT", "DBI", "RSQLite", "dplyr", "ggplot2",
                   "stringr", "lubridate", "rsconnect"))

# 2. Test locally first. Run from the folder that CONTAINS ottawa-speed-app/
shiny::runApp("ottawa-speed-app")

# 3. Connect to shinyapps.io (one time).
#    Log in at https://www.shinyapps.io -> click your name -> Tokens -> Show -> Copy to clipboard,
#    then paste that whole rsconnect::setAccountInfo(...) line into the console and run it.

# 4. Upload
rsconnect::deployApp(
  appDir   = "ottawa-speed-app",
  appFiles = c("global.R", "ui.R", "server.R", "about.R",
               "OttawaSpeedCompliance.sqlite"),
  appName  = "ottawa-speed-cameras"        # becomes part of the URL
)

# 5. After any edit: test locally (step 2), then rerun step 4. The URL stays the same.
