app_dir <- if (dir.exists("inst/shiny-examples/FDPDataAtlas")) {
  "inst/shiny-examples/FDPDataAtlas"
} else {
  system.file("shiny-examples", "FDPDataAtlas", package = "FDPDataAtlas")
}
source(file.path(app_dir, "sidebar.R"))

events <- list()
session <- list(sendCustomMessage = function(type, message) {
  stopifnot(identical(type, "atlas-page-view"))
  events[[length(events) + 1L]] <<- message
})
for (tab in list(NULL, NA_character_, 1, "", "unknown", "data'", c("home", "data"))) {
  push_virtual_page_view(session, "spa-page-load", tab)
}
stopifnot(length(events) == 0L)
tabs <- c("home", "descplots", "heatmap", "data", "data-dictionary", "about")
for (tab in tabs) push_virtual_page_view(session, "spa-page-load", tab)
stopifnot(identical(vapply(events, function(e) e$tab, character(1)), tabs))

if (file.exists("data/metadata.rda")) {
  load("data/metadata.rda")
} else {
  utils::data("metadata", package = "FDPDataAtlas")
}
stopifnot(all(vapply(metadata$data_url, is_catalog_url, logical(1))))
valid <- "https://microdata.unhcr.org/index.php/catalog/123"
invalid <- c(NA_character_, "", "http://example.org", "javascript:void(0)",
             paste0(valid, "'"), paste0(valid, "\n"), sub("org/", "org.example/", valid))
stopifnot(!any(vapply(invalid, is_catalog_url, logical(1))))
studies <- data.frame(
  nation_name = "A & B", statement_title = "<b>Title</b>",
  abstract = "Text <em>only</em>", data_url = c(valid, invalid),
  stringsAsFactors = FALSE
)
markup <- as.character(country_details(studies))
stopifnot(grepl("A &amp; B", markup, fixed = TRUE),
          grepl("&lt;b&gt;Title&lt;/b&gt;", markup, fixed = TRUE),
          grepl("Text &lt;em&gt;only&lt;/em&gt;", markup, fixed = TRUE),
          grepl(paste0('href="', valid, '"'), markup, fixed = TRUE),
          length(gregexpr("href=", markup, fixed = TRUE)[[1]]) == 1L,
          !grepl("<script|onclick=|javascript:|<b>|<em>", markup))
cat("Sidebar checks passed for analytics, catalog links and text rendering.\n")
