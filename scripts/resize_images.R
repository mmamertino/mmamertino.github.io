# Resize large source images for the web. Run from the project root:
#   Rscript scripts/resize_images.R
# Sources live in _archive/images (not committed); outputs go to assets/img.

library(jpeg)
library(png)
library(grid)

resize_to_jpeg <- function(src, dest, width, quality = 86) {
  img <- if (grepl("\\.png$", src)) readPNG(src) else readJPEG(src)
  height <- round(width * dim(img)[1] / dim(img)[2])
  ragg::agg_jpeg(dest, width = width, height = height, units = "px", quality = quality, background = "white")
  grid.newpage()
  grid.raster(img, width = unit(1, "npc"), height = unit(1, "npc"), interpolate = TRUE)
  invisible(dev.off())
  message(dest, ": ", width, "x", height)
}

resize_to_jpeg("_archive/images/home_01.jpg", "assets/img/mariano-mamertino-headshot.jpg", 720)
resize_to_jpeg("_archive/images/home_events_02.png", "assets/img/event-bbc-breakfast-2017.jpg", 1200)
