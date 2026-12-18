is_atlas_tab <- function(tab) {
  is.character(tab) && length(tab) == 1L &&
    tab %in% c("home", "descplots", "heatmap", "data", "data-dictionary", "about")
}

push_virtual_page_view <- function(session, load_type, tab) {
  if (!is_atlas_tab(tab)) return(invisible(NULL))
  session$sendCustomMessage("atlas-page-view", list(load_type = load_type, tab = tab))
}

is_catalog_url <- function(url) {
  is.character(url) && length(url) == 1L && !is.na(url) &&
    grepl("\\Ahttps://microdata\\.unhcr\\.org/index\\.php/catalog/[0-9]+\\z", url, perl = TRUE)
}

country_details <- function(studies) {
  tags <- htmltools::tags
  htmltools::tagList(
    tags$h3(studies$nation_name[[1]]),
    lapply(seq_len(nrow(studies)), function(i) {
      url <- studies$data_url[[i]]
      link <- if (is_catalog_url(url)) {
        tags$a(href = url, target = "_blank", rel = "noopener noreferrer", url)
      } else {
        "Link unavailable"
      }
      tags$details(
        tags$summary(style = "cursor: pointer; color: #0072BC;", studies$statement_title[[i]]),
        "URL: ", link, tags$br(),
        "Abstract: ", studies$abstract[[i]]
      )
    })
  )
}
