# functions_city_boundary.R
# Shared by 03_provenance_checks.R and 04_audit.R, which load it with source().
# It has no number because it is not a step of its own: it only defines
# inside_city(lng, lat), which returns TRUE for each point inside the City of
# San Diego boundary in data/raw/Municipal_Boundaries.geojson.

# ---- City of San Diego boundary -------------------------------------------
boundary_path <- file.path("data", "raw", "Municipal_Boundaries.geojson")
if (!file.exists(boundary_path)) stop(boundary_path, " is missing. Run scripts/01_download_data.R first.")

areas <- jsonlite::fromJSON(boundary_path, simplifyVector = FALSE)$features
areas <- Filter(function(a) identical(a$properties$CODE, "SD"), areas)
if (length(areas) == 0) stop("No City of San Diego area (CODE SD) in ", boundary_path)

# Every side of every boundary line, as start (x1, y1) and end (x2, y2)
ring_sides <- function(ring) {
  x <- vapply(ring, function(p) as.numeric(p[[1]]), 0)
  y <- vapply(ring, function(p) as.numeric(p[[2]]), 0)
  n <- length(x)
  data.frame(x1 = x[-n], y1 = y[-n], x2 = x[-1], y2 = y[-1])
}
sides <- do.call(rbind, lapply(areas, function(a) {
  shapes <- if (a$geometry$type == "Polygon") list(a$geometry$coordinates) else a$geometry$coordinates
  do.call(rbind, lapply(shapes, function(rings) do.call(rbind, lapply(rings, ring_sides))))
}))
sides <- sides[sides$y1 != sides$y2, ]  # level sides never cross the test line

# TRUE for each point inside the boundary. Points are sorted by latitude so that
# each side is only compared with the points at its own height.
inside_city <- function(lng, lat) {
  o  <- order(lat)
  px <- lng[o]
  py <- lat[o]
  inside <- logical(length(px))
  first  <- findInterval(pmin(sides$y1, sides$y2), py, left.open = TRUE) + 1L
  last   <- findInterval(pmax(sides$y1, sides$y2), py, left.open = TRUE)
  for (i in which(first <= last)) {
    k <- first[i]:last[i]
    x_cross <- sides$x1[i] + (py[k] - sides$y1[i]) *
      (sides$x2[i] - sides$x1[i]) / (sides$y2[i] - sides$y1[i])
    hit <- k[px[k] < x_cross]
    inside[hit] <- !inside[hit]
  }
  inside[order(o)]
}
