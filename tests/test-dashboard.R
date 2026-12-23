library(shiny)
setwd("dashboard")
source("app.R", local = TRUE)

stopifnot(nrow(players) == 126, all(players$attempts >= 150),
          all(players$ft >= 0 & players$ft <= 100),
          !anyNA(players), !anyDuplicated(players$player))

testServer(server, {
  session$setInputs(pos = positions, min_fta = 150, xvar = "height",
                    search = "", sort = "ft")
  stopifnot(nrow(filtered()) == 126, nrow(records()) == 126)
  stopifnot(abs(mean(filtered()$ft) - 79.5) < 0.1)
  session$setInputs(pos = "C", min_fta = 300)
  stopifnot(nrow(filtered()) > 0, all(filtered()$position == "C"),
            all(filtered()$attempts >= 300))
  session$setInputs(search = "not-a-player")
  stopifnot(nrow(records()) == 0)
  session$setInputs(pos = positions, min_fta = 150, search = "CURRY")
  stopifnot(nrow(records()) == 1, records()$player == "Stephen Curry")
  session$setInputs(pos = character(0))
  stopifnot(nrow(filtered()) == 0)
})
cat("Dashboard tests passed.\n")

