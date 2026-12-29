# Social preview cards (1200 x 630) for the site and for each post.
# Run from the project root:  Rscript scripts/cards.R
# Titles and dates are read from each post's front matter, so a new post only
# needs this script re-run.

library(dplyr)
library(purrr)
library(grid)

accent <- "#a63d17"
ink    <- "#1c1e21"
muted  <- "#5b616a"

draw_card <- function(path, title, footer) {
  ragg::agg_png(path, width = 1200, height = 630, units = "px", res = 144, background = "white")
  grid.newpage()
  grid.rect(x = 0, y = 1, width = 1, height = unit(14, "pt"), just = c("left", "top"),
            gp = gpar(fill = accent, col = NA))
  grid.text("Mariano Mamertino", x = unit(48, "pt"), y = unit(1, "npc") - unit(64, "pt"), just = "left",
            gp = gpar(fontfamily = "Georgia", fontsize = 17, fontface = "bold", col = accent))
  lines <- strwrap(title, width = 30) %>% paste(collapse = "\n")
  grid.text(lines, x = unit(48, "pt"), y = unit(1, "npc") - unit(104, "pt"), just = c("left", "top"),
            gp = gpar(fontfamily = "Georgia", fontsize = 31, fontface = "bold", col = ink, lineheight = 1.05))
  grid.text(footer, x = unit(48, "pt"), y = unit(40, "pt"), just = "left",
            gp = gpar(fontfamily = "sans", fontsize = 13, col = muted))
  invisible(dev.off())
  message(path)
}

dir.create("assets/img/cards", showWarnings = FALSE, recursive = TRUE)

posts <- list.files("writing/posts", pattern = "index\\.qmd$", recursive = TRUE, full.names = TRUE) %>%
  map(function(f) {
    meta <- rmarkdown::yaml_front_matter(f)
    tibble(slug = basename(dirname(f)), title = meta$title, date = as.Date(meta$date))
  }) %>%
  list_rbind()

# strftime's month names follow the system language, so name the month ourselves
pwalk(posts, function(slug, title, date) {
  footer <- paste(as.integer(format(date, "%d")), month.name[as.integer(format(date, "%m"))], format(date, "%Y"))
  draw_card(file.path("assets/img/cards", paste0(slug, ".png")), title, footer)
})

draw_card("assets/img/social-card.png", "Economist. I study jobs, education and skills.",
          "Senior economist at the Burning Glass Institute")
