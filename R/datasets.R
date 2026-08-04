#' Charger les metadonnees des datasets
#' @keywords internal
load_metadata <- function() {
  # Chemin vers le fichier interne au package
  meta_path <- system.file("extdata", "metadata.json", package = "sencensus")
  if (meta_path == "") {
    stop("Fichier metadata.json introuvable dans le package.")
  }
  jsonlite::fromJSON(meta_path, simplifyDataFrame = TRUE)
}

#' Lister les recensements disponibles
#'
#' @return Un dataframe listant les annees et descriptions des recensements.
#' @export
#' @examples
#' \donttest{
#' list_census()
#' }
list_census <- function() {
  meta <- load_metadata()
  if (nrow(meta) > 0) {
    return(meta[, c("id", "year", "name", "description")])
  }
  return(meta)
}

#' Obtenir les infos d'un dataset specifique
#' @keywords internal
get_dataset_info <- function(dataset_id) {
  meta <- load_metadata()
  # Filtre par id exact ou par year
  match <- meta[meta$id == dataset_id | meta$year == dataset_id, ]
  if (nrow(match) == 0) {
    stop(paste("Aucun dataset trouve pour l'identifiant:", dataset_id))
  }
  return(match[1, ])
}

#' Charger un dataset dans R
#'
#' @param dataset_id L'identifiant (ex: 2013, "projection", "coordonnées")
#' @return Un data.frame ou tibble avec les donnees
#' @export
#' @examples
#' \donttest{
#' # Doit etre precede par un telechargement avec download()
#' # load_dataset("projection")
#' }
load_dataset <- function(dataset_id) {
  info <- get_dataset_info(dataset_id)
  filename <- info$file_name
  filepath <- get_cached_file_path(filename)
  
  if (!file.exists(filepath)) {
    stop(sprintf("Le fichier %s n'a pas ete trouve. Veuillez executer sencensusR::download('%s') d'abord.", filename, dataset_id))
  }
  
  message(sprintf("Chargement des donnees pour %s depuis le cache...", dataset_id))
  
  if (info$format == "csv") {
    # Test tryCatch pour readr
    res <- tryCatch({
      readr::read_csv(filepath, show_col_types = FALSE)
    }, error = function(e) {
      message("Avertissement: read_csv a echoue, essai avec sep=';'")
      readr::read_csv2(filepath, show_col_types = FALSE)
    })
    return(res)
  } else if (info$format %in% c("xls", "xlsx")) {
    return(readxl::read_excel(filepath))
  } else {
    stop(sprintf("Format non supporte: %s", info$format))
  }
}
