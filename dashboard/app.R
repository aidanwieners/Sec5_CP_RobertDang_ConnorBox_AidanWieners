library(shiny)
library(bslib)
library(ggplot2)

raw <- read.csv("NBAPlayerStats.csv", check.names = FALSE, stringsAsFactors = FALSE,
                encoding = "UTF-8")
players <- data.frame(
  player = raw[["Player"]], team = raw[["Team"]], position = raw[["Position"]],
  games = as.numeric(raw[["GP"]]),
  minutes = as.numeric(gsub(",", "", raw[["MIN (Total)"]])),
  ft = as.numeric(sub("%", "", raw[["FT%"]])),
  attempts = as.numeric(raw[["FTA"]]),
  wingspan = as.numeric(raw[["Wingspan (in)"]]),
  height = as.numeric(raw[["Height (in)"]]),
  stringsAsFactors = FALSE
)
positions <- c("PG", "SG", "SF", "PF", "C")
palette <- c(PG = "#007d82", SG = "#3974b8", SF = "#8a5cb1",
             PF = "#c16c26", C = "#b74558")
theme_set(theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), panel.grid.major = element_line(colour = "#e4e9ed"),
        plot.background = element_rect(fill = "white", colour = NA),
        plot.title = element_text(face = "bold", colour = "#172d40"),
        axis.title = element_text(colour = "#41566a"),
        legend.position = "bottom", legend.title = element_blank()))

ui <- page_fluid(
  theme = bs_theme(version = 5, bootswatch = "flatly", primary = "#007d82"),
  tags$head(tags$style(HTML("
    body {background:#f2f5f7; color:#172d40}
    .container-fluid {max-width:1440px; padding:0 24px 32px}
    .mast {background:#142b40;color:#fff;padding:28px 28px 25px;border-radius:0 0 18px 18px;margin:0 0 22px}
    .mast h1 {font-size:clamp(1.8rem,4vw,3rem);font-weight:750;letter-spacing:-.045em;margin:3px 0}
    .mast p {color:#d1e2ea;margin:4px 0 0}
    .eyebrow {text-transform:uppercase;letter-spacing:.15em;font-size:.75rem;font-weight:700;color:#70d4cc}
    .panel {background:white;border:1px solid #d9e2e7;border-radius:14px;padding:18px;margin-bottom:18px;box-shadow:0 2px 6px #172d4008}
    .panel h2 {font-size:1.22rem;font-weight:700;margin:0 0 8px}
    .muted {color:#526678;font-size:.9rem}
    .metrics {display:grid;grid-template-columns:repeat(auto-fit,minmax(145px,1fr));gap:12px;margin-bottom:18px}
    .metric {background:white;border:1px solid #d9e2e7;border-radius:12px;padding:15px 17px;border-top:4px solid #007d82}
    .metric .label {font-size:.83rem;color:#526678;font-weight:650}
    .metric .value {font-size:1.9rem;font-weight:750;letter-spacing:-.04em;line-height:1.25}
    .layout {display:grid;grid-template-columns:minmax(190px,240px) minmax(0,1fr);gap:18px}
    .charts {display:grid;grid-template-columns:1.45fr 1fr;gap:16px}
    .charts .panel {min-width:0}
    .table-wrap {overflow:auto}
    .table {font-size:.91rem;white-space:nowrap}
    .btn-primary {background:#007d82;border-color:#007d82}
    @media(max-width:950px) {.charts{grid-template-columns:1fr}}
    @media(max-width:700px) {.layout{grid-template-columns:1fr}.container-fluid{padding:0 12px 20px}.mast{padding:20px}}
  "))),
  tags$header(class = "mast",
    div(class = "eyebrow", "Basketball analytics · 2025–26"),
    h1("NBA free throw explorer"),
    p("Explore how shooting accuracy varies with position and physical measurements.")),
  div(class = "layout",
    tags$aside(class = "panel",
      h2("Filters"),
      p(class = "muted", "All views use the selected player group."),
      checkboxGroupInput("pos", "Position", choices = positions, selected = positions),
      sliderInput("min_fta", "Minimum free throw attempts", min = 150, max = 600,
                  value = 150, step = 25),
      actionButton("reset", "Reset filters", class = "btn-outline-secondary"),
      hr(),
      p(class = "muted", "Source: team-compiled 2025–26 regular season snapshot.")),
    tags$main(
      uiOutput("metrics"),
      div(class = "charts",
        tags$section(class = "panel",
          h2("Accuracy and player attributes"),
          selectInput("xvar", "Horizontal axis",
                      choices = c("Height (in)" = "height", "Wingspan (in)" = "wingspan",
                                  "Free throw attempts" = "attempts")),
          plotOutput("scatter", height = "330px", click = "scatter_click"),
          p(class = "muted", "Select a point to inspect a player. The line shows a descriptive linear fit.")),
        tags$section(class = "panel",
          h2("Accuracy by position"),
          p(class = "muted", "Mean of individual player percentages."),
          plotOutput("positions_plot", height = "390px"))),
      tags$section(class = "panel",
        h2("Player detail"),
        uiOutput("detail")),
      tags$section(class = "panel",
        h2("Player records"),
        textInput("search", "Search player or team", placeholder = "Enter a name or team"),
        selectInput("sort", "Sort by", choices = c("Highest FT%" = "ft",
                    "Most attempts" = "attempts", "Tallest" = "height", "Player name" = "player")),
        div(class = "table-wrap", tableOutput("records")),
        downloadButton("download", "Download filtered CSV")),
      tags$section(class = "panel",
        h2("Methods and attribution"),
        p("The team manually transcribed public NBA statistics from Databallr. The original report describes collection on April 28, 2026. The dataset contains players with at least 150 free throw attempts."),
        p("FT% is the percentage recorded for each player. The headline and position means give each player equal weight. Rounded source percentages are used as provided. Correlations describe this selected sample and do not establish causation."),
        p("Original analysis by Aidan Wieners, Robert Dang, and Connor Box. ",
          tags$a(href = "https://github.com/Stat184-Spring2026/Sec5_CP_RobertDang_ConnorBox_AidanWieners",
                 "View original team repository"), " · ",
          tags$a(href = "https://databallr.com/stats", "Databallr")))))
)

server <- function(input, output, session) {
  filtered <- reactive({
    players[players$position %in% input$pos & players$attempts >= input$min_fta, , drop = FALSE]
  })
  selected <- reactiveVal(NULL)
  observeEvent(input$reset, {
    updateCheckboxGroupInput(session, "pos", selected = positions)
    updateSliderInput(session, "min_fta", value = 150)
    updateSelectInput(session, "xvar", selected = "height")
    updateTextInput(session, "search", value = "")
    updateSelectInput(session, "sort", selected = "ft")
    selected(NULL)
  })
  output$metrics <- renderUI({
    d <- filtered()
    x <- input$xvar
    correlation <- if (nrow(d) >= 3 && sd(d[[x]]) > 0 && sd(d$ft) > 0)
      sprintf("%+.2f", cor(d[[x]], d$ft)) else "—"
    card <- function(label, value) div(class = "metric", div(class = "label", label),
                                     div(class = "value", value))
    div(class = "metrics", card("Players", nrow(d)),
        card("Mean FT%", if (nrow(d)) sprintf("%.1f%%", mean(d$ft)) else "—"),
        card("Median attempts", if (nrow(d)) format(median(d$attempts), trim = TRUE) else "—"),
        card("Pearson r · selected axis", correlation))
  })
  output$scatter <- renderPlot({
    d <- filtered()
    validate(need(nrow(d) > 0, "Select a position or lower the attempts threshold."))
    x <- input$xvar
    labels <- c(height = "Height (in)", wingspan = "Wingspan (in)", attempts = "Free throw attempts")
    p <- ggplot(d, aes(x = .data[[x]], y = ft, colour = position)) +
      geom_point(size = 2.8, alpha = .82) +
      scale_colour_manual(values = palette, limits = positions, drop = TRUE) +
      labs(x = labels[[x]], y = "Free throw accuracy (%)")
    if (nrow(d) >= 3 && sd(d[[x]]) > 0)
      p <- p + geom_smooth(aes(group = 1), method = "lm", formula = y ~ x,
                           se = FALSE, colour = "#263c50", linewidth = .7)
    p
  })
  observeEvent(input$scatter_click, {
    d <- filtered()
    if (nrow(d)) {
      hit <- nearPoints(d, input$scatter_click, xvar = input$xvar, yvar = "ft",
                        threshold = 15, maxpoints = 1)
      if (nrow(hit)) selected(hit$player[1])
    }
  })
  output$positions_plot <- renderPlot({
    d <- filtered()
    validate(need(nrow(d) > 0, "No players match the filters."))
    s <- do.call(rbind, lapply(positions[positions %in% d$position], function(p) {
      v <- d$ft[d$position == p]
      data.frame(position = p, mean_ft = mean(v), n = length(v))
    }))
    s$position <- factor(s$position, levels = positions)
    ggplot(s, aes(position, mean_ft, fill = position)) +
      geom_col(width = .65, show.legend = FALSE) +
      geom_text(aes(label = sprintf("%.1f%%\nn=%d", mean_ft, n)), vjust = -0.25, size = 3.5) +
      scale_fill_manual(values = palette) + coord_cartesian(ylim = c(0, 100), clip = "off") +
      labs(x = "Position", y = "Mean FT%") +
      theme(panel.grid.major.x = element_blank())
  })
  output$detail <- renderUI({
    d <- filtered()
    if (!nrow(d)) return(p(class = "muted", "No matching players."))
    choices <- sort(d$player)
    current <- selected()
    if (is.null(current) || !current %in% choices) current <- choices[1]
    p <- d[match(current, d$player), ]
    tagList(selectInput("player", "Player", choices = choices, selected = current),
            uiOutput("player_card"))
  })
  output$player_card <- renderUI({
    d <- filtered()
    req(input$player %in% d$player)
    p <- d[match(input$player, d$player), ]
    div(class = "metrics",
        lapply(list(c("Team / position", paste(p$team, p$position, sep = " · ")),
                    c("FT%", sprintf("%.1f%%", p$ft)), c("Attempts", p$attempts),
                    c("Height", paste0(p$height, " in")), c("Wingspan", paste0(p$wingspan, " in"))),
               function(v) div(class = "metric", div(class = "label", v[1]), div(class = "value", v[2]))))
  })
  observeEvent(input$player, { if (nzchar(input$player)) selected(input$player) })
  records <- reactive({
    d <- filtered()
    q <- trimws(input$search)
    if (nzchar(q)) d <- d[grepl(tolower(q), tolower(d$player), fixed = TRUE) |
                            grepl(tolower(q), tolower(d$team), fixed = TRUE), , drop = FALSE]
    key <- input$sort
    d[order(d[[key]], decreasing = key != "player"), , drop = FALSE]
  })
  output$records <- renderTable({
    d <- records()
    data.frame(Player = d$player, Team = d$team, Position = d$position,
               Games = d$games, `FT%` = d$ft, Attempts = d$attempts,
               `Height (in)` = d$height, `Wingspan (in)` = d$wingspan, check.names = FALSE)
  }, striped = TRUE, spacing = "s", rownames = FALSE)
  output$download <- downloadHandler(
    filename = function() "nba-free-throws-filtered.csv",
    content = function(file) write.csv(records(), file, row.names = FALSE, fileEncoding = "UTF-8"))
}

shinyApp(ui, server)

