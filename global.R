# global.R
# Shiny runs this file once, before ui.R and server.R, so anything
# defined here (the data, the choice lists) is visible to both of them.

library(shiny)
library(DBI)
library(RSQLite)
library(dplyr)
library(ggplot2)
library(stringr)
library(lubridate)
library(DT)

# ---- Load the data -------------------------------------------------------
con <- dbConnect(RSQLite::SQLite(), "OttawaSpeedCompliance.sqlite")
speed_raw <- dbGetQuery(con, "SELECT * FROM speed")
dbDisconnect(con)

# ---- Clean it ------------------------------------------------------------
# * Dates are stored as DAYS since 1970-01-01, so use as.Date (not as.POSIXct).
# * 14 rows have no AvgSpeed: 13 months where a camera recorded nothing
#   (every other column is 0) and 1 broken row where the values are shifted
#   one column to the left. Dropping NA AvgSpeed removes all of them.
speed <- speed_raw |>
  filter(!is.na(AvgSpeed)) |>
  mutate(
    date         = as.Date(Date_of_Data_Collection, origin = "1970-01-01"),
    install_date = as.Date(Camera_Install_Year, origin = "1970-01-01"),
    site         = str_extract(Location, "^E\\d{3}"),          # "E001"
    street       = str_remove(Location, "^E\\d{3} - "),        # "Longfields Dr. between ..."
    road         = str_remove(street, " between.*$"),          # "Longfields Dr."
    label        = paste(site, road),                          # "E001 Longfields Dr."
    phase        = factor(Data_Type,
                          levels = c("Pre ASE Installation", "ASE Active", "ASE Removed"),
                          labels = c("Before cameras", "Cameras active", "Cameras removed")),
    camera       = factor(camera_on, levels = c(0, 1),
                          labels = c("Camera off", "Camera on")),
    year         = year(date)
  )

# Key dates for the plots
install_date <- min(speed$install_date)                                   # 2020-07-15
removal_date <- min(speed$date[speed$phase == "Cameras removed"])         # 2025-11-01

# ---- Choice lists used by the ui ------------------------------------------
metric_choices <- c(
  "Average speed (km/h)"             = "AvgSpeed",
  "85th percentile speed (km/h)"     = "Pct85th",
  "% of drivers complying"           = "PctCompliance",
  "% of high-end speeders"           = "PctHighEndSpeeders"
)

site_lookup  <- distinct(speed, site, label) |> arrange(site)
site_choices <- setNames(site_lookup$site, site_lookup$label)

data_source <- "Source: City of Ottawa Open Data, Automated Speed Enforcement (ASE) compliance data"
