#' Obtenir le dictionnaire des variables
#'
#' @param year L'annee du recensement (ex: 2023)
#' @return Un data.frame avec le dictionnaire
#' @export
get_dictionary <- function(year) {
  filename <- sprintf("dict_%s.json", year)
  dict_path <- system.file("extdata", filename, package = "sencensusR")
  
  if (dict_path == "") {
    stop(sprintf("Dictionnaire introuvable pour l'annee %s", year))
  }
  
  jsonlite::fromJSON(dict_path, simplifyDataFrame = TRUE)
}

#' Chercher des variables dans le dictionnaire
#'
#' @param keyword Mot-cle a chercher
#' @param year L'annee du recensement (par defaut 2023)
#' @return Un data.frame avec les correspondances
#' @export
search_variables <- function(keyword, year = 2023) {
  df <- get_dictionary(year)
  # Recherche insensible a la casse
  matches <- df[grepl(keyword, df$description, ignore.case = TRUE), ]
  return(matches)
}
