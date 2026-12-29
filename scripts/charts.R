# Charts for the featured reports on the home page.
# Run from the project root:  Rscript scripts/charts.R
#
# Every number below is a published figure, typed in from the report named in the
# source note. Nothing is estimated or re-computed here.

library(dplyr)
library(tidyr)
library(ggplot2)

# Two series colours, checked for colour-blind separation; text stays in ink colours.
col_blue   <- "#257de0"
col_orange <- "#f47230"
ink        <- "#1c1e21"
ink_muted  <- "#5b616a"
grid_col   <- "#e6e3dc"

theme_site <- function() {
  theme_minimal(base_size = 13, base_family = "sans") +
    theme(
      # White background by house rule, also when the page is in dark mode
      plot.background    = element_rect(fill = "white", colour = NA),
      panel.background   = element_rect(fill = "white", colour = NA),
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_blank(),
      panel.grid.major.x = element_line(colour = grid_col, linewidth = 0.4),
      axis.title         = element_text(colour = ink_muted, size = 10.5),
      axis.text          = element_text(colour = ink_muted, size = 10.5),
      axis.text.y        = element_text(colour = ink, size = 11.5, hjust = 0, lineheight = 0.95),
      plot.title         = element_text(colour = ink, face = "bold", size = 15, lineheight = 1.05, margin = margin(b = 6)),
      plot.subtitle      = element_text(colour = ink_muted, size = 11, lineheight = 1.1, margin = margin(b = 12)),
      plot.caption       = element_text(colour = ink_muted, size = 9, hjust = 0, margin = margin(t = 12)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      legend.position    = "top",
      legend.justification = "left",
      legend.title       = element_blank(),
      legend.text        = element_text(colour = ink, size = 10.5),
      legend.margin      = margin(0, 0, 0, 0),
      plot.margin        = margin(16, 20, 12, 16)
    )
}

save_chart <- function(plot, name) {
  # 600 x 440 CSS pixels, rendered at 2x for sharp text on high-density screens.
  # Kept small on purpose so the labels stay readable when the chart shrinks to a phone.
  ggsave(file.path("assets", "charts", paste0(name, ".png")), plot,
         device = ragg::agg_png, width = 6.25, height = 4.6, dpi = 192, bg = "white")
}

# ---- Fewer Rungs, New Bridges (November 2026), Finding 1 ----------------------
# "Among the one-third of occupations most exposed to AI, employment in those that
# tilt toward automation fell by about 820,000 between May 2023 and May 2025, while
# employment in those that tilt toward augmentation grew by 1.4 million."
frnb <- tibble(
  group  = c("Jobs where AI mainly\nhelps workers", "Jobs where AI could do\nmuch of the work"),
  change = c(1.4, -0.82),
  label  = c("+1.4 million", "\u2212820,000")
) %>%
  mutate(group = factor(group, levels = rev(group)))

p_frnb <- ggplot(frnb, aes(x = change, y = group, fill = group)) +
  geom_col(width = 0.5) +
  geom_vline(xintercept = 0, colour = ink, linewidth = 0.5) +
  geom_text(aes(label = label, hjust = if_else(change > 0, -0.12, 1.12)),
            colour = ink, fontface = "bold", size = 4.4) +
  scale_fill_manual(values = setNames(c(col_blue, col_orange), levels(frnb$group)[2:1]), guide = "none") +
  scale_x_continuous(limits = c(-1.6, 2.4), breaks = seq(-1, 2, 1),
                     labels = function(x) if_else(x == 0, "0", sprintf("%+.1fm", x))) +
  labs(
    title    = "Jobs grew where AI helps workers\nand shrank where it could do the work",
    subtitle = "Change in US employment, May 2023 to May 2025, among the third of\noccupations most exposed to AI",
    x = "Change in employment (millions of jobs)", y = NULL,
    caption  = "Source: Burning Glass Institute and RAISE US, Fewer Rungs, New Bridges\n(November 2026)."
  ) +
  theme_site()

save_chart(p_frnb, "fewer-rungs-new-bridges")

# ---- No Country for Young Grads (July 2025), Chart 4, "All occupations" -------
period_labels <- c(before = "2018\u201319", latest = "Past 24 months")

ncyg <- tribble(
  ~age,              ~before, ~latest,
  "Ages 22\u201327",  3.7,     4.7,
  "Ages 28\u201334",  2.0,     2.5,
  "Ages 35\u201344",  1.7,     1.9,
  "Ages 45+",         2.3,     2.2
) %>%
  mutate(age = factor(age, levels = rev(age)))

ncyg_long <- ncyg %>%
  pivot_longer(-age, names_to = "period", values_to = "rate") %>%
  mutate(period = factor(period_labels[period], levels = period_labels)) %>%
  group_by(age) %>%
  # put each value label on the outer side of its dot so the pair never collides
  mutate(side = if_else(rate == max(rate), "right", "left")) %>%
  ungroup()

p_ncyg <- ggplot(ncyg_long, aes(x = rate, y = age)) +
  geom_line(aes(group = age), colour = "#cfcbc2", linewidth = 2.4, lineend = "round") +
  # white ring keeps the two dots distinct where they overlap (ages 45+)
  geom_point(aes(fill = period), shape = 21, colour = "white", stroke = 1.1, size = 4.6) +
  geom_text(aes(label = sprintf("%.1f%%", rate), hjust = if_else(side == "right", -0.45, 1.45)),
            colour = ink, size = 4) +
  scale_fill_manual(values = setNames(c(col_blue, col_orange), period_labels)) +
  scale_x_continuous(limits = c(1, 5.3), breaks = 1:5, labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Unemployment rose most for the youngest\ncollege graduates",
    subtitle = "Unemployment rate of US workers with a bachelor's degree\nor higher, by age",
    x = "Unemployment rate", y = NULL,
    caption  = "Source: Burning Glass Institute, No Country for Young Grads (July 2025), Chart 4.\nAxis starts at 1%."
  ) +
  theme_site()

save_chart(p_ncyg, "no-country-for-young-grads")
