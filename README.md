# What Is the Efficacy of Ottawa's Speed Cameras?

An interactive R Shiny app that looks at whether Ottawa's automated speed enforcement (ASE) cameras actually slowed drivers down, and what happened when they were switched off.

**Live app:** https://vish-rajesh.shinyapps.io/ottawa-speed-cameras/
_(Hosted on the free tier, so it may take a few seconds to wake up.)_

## The question

In July 2020 the City of Ottawa turned on its first eight speed cameras, most of them in community safety zones near schools. In November 2025 the cameras were switched off. That gives three periods to compare at the same eight roads: **before** the cameras, **while they were running**, and **after they were removed**.

## What the data shows

Averages across the eight locations:

| Period | Average speed (km/h) | Drivers complying with the limit | High-end speeders |
|---|---|---|---|
| Before cameras | 52.1 | 15.1% | 14.0% |
| Cameras active | 41.8 | 76.6% | 1.3% |
| Cameras removed | 47.1 | 41.2% | 4.5% |

- With the cameras on, average speed dropped by about 10 km/h and compliance went from about 1 in 7 drivers to about 3 in 4.
- Speeds kept slowly falling over the five years the cameras ran.
- After the cameras were removed, speeds climbed back within months, though not all the way to where they started.
- A Welch two-sample t-test comparing camera-on and camera-off months gives a difference in average speed of about 6.4 km/h (95% CI 4.6 to 8.1 km/h, p < 0.001).

**Caveats:** there is only one "before" month per location, and months from the same road are not fully independent, so the t-test is a rough guide rather than proof of cause. The data also measures speed, not collisions or injuries.

## Features

- **The story:** compare before, during and after for each location and on average.
- **Over time:** monthly values at every location, with an optional LOESS trend line and adjustable span.
- **Camera on vs off:** boxplot or histogram, plus a Welch t-test at a 90%, 95% or 99% confidence level, explained in plain English.
- **Data:** a searchable table of the cleaned data.
- Filters for measurement (average speed, 85th percentile speed, % complying, % high-end speeders), camera location, year range, and a speed limit reference line.

## Data

Source: City of Ottawa Open Data, Automated Speed Enforcement (ASE) compliance data, stored in `OttawaSpeedCompliance.sqlite` (table `speed`). There are 576 monthly records from June 2018 to July 2026 after cleaning.

Cleaning steps:
- Read the table from SQLite with DBI/RSQLite.
- Converted the dates, which are stored as days since 1970-01-01, using `as.Date()`.
- Dropped 14 unusable rows: 13 months where a camera recorded nothing, and one row with values shifted into the wrong columns.
- Pulled site codes (E001 to E008) and road names out of the location text with regular expressions.

## Run it locally

```r
install.packages(c("shiny", "DT", "DBI", "RSQLite", "dplyr", "ggplot2", "stringr", "lubridate"))
shiny::runApp()
```

Run this from the project folder.

## Files

| File | Purpose |
|---|---|
| `global.R` | Loads and cleans the data; shared by the UI and server |
| `ui.R` | Layout, inputs and tabs |
| `server.R` | Filtering, plots and the t-test |
| `about.R` | The About tab |
| `deploy.R` | Steps for deploying to shinyapps.io |

## Built with

R, shiny, DBI, RSQLite, dplyr, stringr, lubridate, ggplot2, DT.

## Author

Vish Rajesh, Data Science at Carleton University. Built for DATA 2500 (Fall 2026).
