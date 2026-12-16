
#' Import
#'
#' @description
#' Import external file as a new item group.
#'
#' @param config the YAML config of the project.
#' @param item_id the id of the item group to create.
#' @param file the file to import (passed to readr::read_delim()).
#' @param col_id an optional column name for the id.
#' @param force_id if the id column should be computed anyway (see details).
#' @param skip_save if saving the YAML config should be skipped.
#' @param path optional, the path where to store the item file.
#' @param ... additional arguments to pass to readr::read_delim()
#'
#' @details
#' When `force_id` is TRUE, then any existing 'id' column will be overwritten
#' with new unique ids.
#' This parameter will be ignored when `col_id` is provided.
#'
#' If provided, `col_id` must be the name of a 'numeric' column.
#'
#' `skip_save` is useful when the YAML config object is stored in a reactive
#' object that triggers some sort of auto save. This is the case within the
#' Admin Console.
#'
#' @seealso [readr::read_delim()]
#'
#' @returns the updated YAML config (invisibly)
#' @export
#'
#' @examples
#' \dontrun{
#' # assuming R_KITEMS_PATH is set
#' import(config = c_create("test"), item_id = "foo", file = "./data.csv")
#' }

import <- function(config, item_id, file, col_id = NULL, force_id = FALSE, skip_save = FALSE,
                   path = Sys.getenv("R_KITEMS_PATH"), ...){

  # check arg
  check_path(path)

  # read the file
  raw <- readr::read_delim(file, ...)

  # ////////////////////////////////////////////////////////////////////////////
  # Manage id

  # check col_id
  if(!is.null(col_id)){
    if(!col_id %in% names(raw))
      stop(col_id, "column is not found!")

  } else {

    # or detect id column
    if(!force_id)
      if("id" %in% names(raw)){
        catl("Existing id column detected")
        col_id <- "id"}

  }

  # compute or check ids
  if(is.null(col_id)){

    # generate ids
    catl("Generate uuid(s)")
    raw$id <- replicate(nrow(raw), ktools::uuid())

  } else {

    # check col type
    if(!inherits(raw[[col_id]], "numeric"))
      stop("Id column type must be 'numeric'", col_id)

    # check duplicated ids
    if(any(duplicated(raw[[col_id]])))
      stop("Duplicate values found in id column", col_id)

    if(col_id != "id"){
      catl("Rename", col_id, "into id")
      raw <- raw |>
        dplyr::select(-dplyr::any_of("id")) |>
        dplyr::rename(id = !!col_id)}

  }

  # ////////////////////////////////////////////////////////////////////////////
  # Attributes & types

  # extract types
  catl("Extract column names & types")
  col_types <- sapply(raw, \(x) class(x)[1])
  names(col_types) <- tolower(names(col_types))
  colnames(raw) <- names(col_types)


  # ////////////////////////////////////////////////////////////////////////////
  # Update config

  # add item group
  config <- ci_append(config,
                      ci_create(id = item_id))

  # add attributes to item group
  config <- do.call(ca_append,
                    c(list(config, item_id),
                      lapply(names(col_types)[!names(col_types) %in% "id"],
                             \(x) attribute = ca_create(name = x,
                                                        type = col_types[[x]]))))

  # save
  if(!skip_save){
    catl("Save config")
    config_write(config, path)}


  # ////////////////////////////////////////////////////////////////////////////
  # Create items

  connector <- ci_connector(config, item = item_id)
  if(!dir.exists(connector$path))
    dir.create(connector$path)

  item_save(data = raw,
            connector = connector)


  # ////////////////////////////////////////////////////////////////////////////
  # return
  invisible(config)

}
