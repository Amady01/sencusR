#' Telecharger un dataset du recensement
#'
#' @param dataset_id L'identifiant du dataset (ex: 2013, "projection")
#' @param force Telecharger meme si le fichier est deja en cache
#' @export
#' @examples
#' \dontrun{
#' download("projection")
#' download(2023, force = TRUE)
#' }
download <- function(dataset_id, force = FALSE) {
  info <- get_dataset_info(dataset_id)
  url <- info$url
  filename <- info$file_name
  
  if (is.null(url) || is.na(url)) {
    stop(sprintf("Aucune URL de telechargement pour le dataset %s", dataset_id))
  }
  
  if (is_cached(filename) && !force) {
    message(sprintf("Les donnees pour %s sont deja en cache.", dataset_id))
    return(invisible(get_cached_file_path(filename)))
  }
  
  filepath <- get_cached_file_path(filename)
  message(sprintf("Telechargement du dataset %s depuis %s...", dataset_id, url))
  
  res <- httr::GET(url, httr::write_disk(filepath, overwrite = TRUE), httr::progress())
  httr::stop_for_status(res)
  
  message(sprintf("Telechargement termine. Fichier sauvegarde sous %s", filepath))
  return(invisible(filepath))
}
