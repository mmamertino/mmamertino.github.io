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

# Cut rows off the top of a photo, e.g. to turn a 4:3 picture into the 16:9
# shape the event thumbnails use while keeping the people and name plates.
crop_top_to_jpeg <- function(src, dest, rows_off_top, quality = 0.9) {
  img <- readJPEG(src)
  writeJPEG(img[(rows_off_top + 1):dim(img)[1], , , drop = FALSE], dest, quality = quality)
  message(dest, ": ", dim(img)[2], "x", dim(img)[1] - rows_off_top)
}

resize_to_jpeg("_archive/images/home_01.jpg", "assets/img/mariano-mamertino-headshot.jpg", 720)
resize_to_jpeg("_archive/images/home_events_02.png", "assets/img/event-bbc-breakfast-2017.jpg", 1200)
crop_top_to_jpeg("_archive/images/nabe-rome-2026.jpg", "assets/img/event-nabe-rome-2026.jpg", 150)
