# NBA Free Throw Explorer

An interactive R Shiny dashboard exploring how free throw accuracy varies with player height, wingspan, attempts, and position. Built as a portfolio extension of a STAT 184 team analysis.

**[Launch the live dashboard](https://aidanwieners.shinyapps.io/nba-free-throw-explorer/)**

![Height and free throw accuracy by position](assets/free-throw-preview.png)

## What the dashboard does

- Filters 126 players by position and minimum free throw attempts.
- Compares accuracy across positions and explores height, wingspan, and attempts with a descriptive linear fit and Pearson correlation.
- Lets visitors inspect individual players, search and sort records, and download the filtered data.
- Displays the sample size and explains the calculation methods.

## Findings

In this 2025-26 regular-season snapshot, the mean individual free throw percentage is 79.5%. Height and accuracy have a Pearson correlation of approximately -0.38. Position averages range from about 73.5% for centers to 82.2% for point guards.

These are descriptive associations in a selected sample of players with at least 150 attempts. The position means give each player equal weight. The source percentages are rounded, and the analysis does not establish causation.

## Run locally

Install R and the following packages.

~~~r
install.packages(c("shiny", "bslib", "ggplot2"))
~~~

From the repository root, run the app in R.

~~~r
shiny::runApp("dashboard")
~~~

Run the checks and regenerate the preview from the repository root.

~~~sh
Rscript tests/test-dashboard.R
Rscript scripts/render-preview.R
~~~

## Project files

| Path | Purpose |
| --- | --- |
| `dashboard/app.R` | Shiny interface, filters, charts, and download |
| `dashboard/NBAPlayerStats.csv` | Data bundled with the deployed app |
| `NBAPlayerStats.csv` | Original team dataset |
| `tests/test-dashboard.R` | Data and server behavior checks |
| `scripts/render-preview.R` | Recreates the README figure |
| `Stat 184 QMD.qmd` | Original team analysis and report |

Keep the dashboard CSV in sync with the root CSV when updating the data.

## Deployment

The live app is hosted on shinyapps.io. To publish changes from R, configure your own shinyapps.io account with the `rsconnect` package and run the following from the repository root.

~~~r
rsconnect::deployApp(
  appDir = "dashboard",
  account = "aidanwieners",
  appName = "nba-free-throw-explorer"
)
~~~

Keep deployment tokens and secrets out of the repository. See the [Posit deployment guide](https://docs.posit.co/shinyapps.io/guide/getting_started/) for account setup.

## Data and credits

The original analysis was a STAT 184 team project by Aidan Wieners, Robert Dang, and Connor Box. The team manually compiled the public NBA statistics from [Databallr](https://databallr.com/stats). The original report describes the collection process and limitations.

[Original team repository](https://github.com/Stat184-Spring2026/Sec5_CP_RobertDang_ConnorBox_AidanWieners) · [Original report](Stat%20184%20QMD.qmd)

