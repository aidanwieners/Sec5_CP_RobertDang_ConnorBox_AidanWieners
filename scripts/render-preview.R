library(ggplot2)
d <- read.csv("NBAPlayerStats.csv", check.names = FALSE, encoding = "UTF-8")
d$ft <- as.numeric(sub("%", "", d[["FT%"]]))
d$height <- d[["Height (in)"]]
d$Position <- factor(d$Position, levels = c("PG", "SG", "SF", "PF", "C"))
colors <- c(PG = "#007d82", SG = "#3974b8", SF = "#8a5cb1",
            PF = "#c16c26", C = "#b74558")
p <- ggplot(d, aes(height, ft, colour = Position)) +
  geom_point(size = 3, alpha = .85) +
  geom_smooth(aes(group = 1), method = "lm", formula = y ~ x, se = FALSE,
              colour = "#263c50", linewidth = .85) +
  scale_colour_manual(values = colors) +
  labs(title = "Height and free throw accuracy",
       subtitle = "2025-26 regular season | 126 players with at least 150 attempts",
       x = "Height (inches)", y = "Free throw percentage", colour = "Position",
       caption = "Source: team-compiled Databallr snapshot. Line is a descriptive linear fit.") +
  theme_minimal(base_size = 15) +
  theme(plot.title = element_text(face = "bold", colour = "#142b40", size = 22),
        plot.subtitle = element_text(colour = "#526678"),
        panel.grid.minor = element_blank(), legend.position = "bottom",
        plot.background = element_rect(fill = "white", colour = NA),
        plot.margin = margin(18, 22, 14, 18))
dir.create("assets", showWarnings = FALSE)
ggsave("assets/free-throw-preview.png", p, width = 9, height = 5.4, dpi = 140)

