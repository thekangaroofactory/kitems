
#' Import Module UI
#'
#' @param id the id of the module.
#'
#' @returns an HTML container
#' @keywords internal
#'
#' @examples
#' \dontrun{
#' admin_import_ui(id = "import")
#' }

admin_import_ui <- function(id){

  # namespace
  ns <- NS(id)

  # return wizard component
  bslib::navset_hidden(
    id = ns("import"),

    # -- step 1
    bslib::nav_panel(
      title = "step_1",
      p("Define the new item group:"),
      textInput(inputId = ns("import_id"), label = "Id"),
      div(id = ns("import_id_valid")),
      textInput(inputId = ns("import_desc"), label = "Description"),
      actionButton(inputId = ns("next_1"), label = "Next", class = "btn-primary")),

    # -- step 2
    bslib::nav_panel(
      title = "step_2",
      p("Select the data source:"),
      fileInput(inputId = ns("import_file"), label = "File"),
      actionButton(inputId = ns("prev_2"), label = "Previous"),
      actionButton(inputId = ns("next_2"), label = "Next", class = "btn-primary")),

    # -- step 3
    bslib::nav_panel(
      title = "step_3",
      p("Select the id colum:"),
      p("Available choices have been checked against duplicated values."),
      selectInput(inputId = ns("import_id_col"), label = "Id column", choices = NULL),
      checkboxInput(inputId = ns("import_id_force"), label = "Force compute"),
      p(class = "small fw-light", "Note: when a column named 'id' already exists, it is possible to force compute its values."),
      actionButton(inputId = ns("prev_3"), label = "Previous"),
      actionButton(inputId = ns("next_3"), label = "Next", class = "btn-primary")),

    # -- step 3
    bslib::nav_panel(
      title = "step_4",
      p("Summary:"),
      uiOutput(outputId = ns("summary")),
      p("Please check and confirm import."))

  )

}

#' Import Module Server
#'
#' @param id the id of the module.
#' @param config the YAML config of the project.
#' @param reserved an optional list of reserved names (see details).
#' @param path an optional path where to store the imported data.
#'
#' @details
#' By default, `reserved` is extracted from the `config` existing items.
#'
#' @returns a reactive reference (holding the new config after import)
#' @keywords internal
#'
#' @examples
#' \dontrun{
#' admin_import_server(id = "import", config = c_create(project = "test"))
#' }

admin_import_server <- function(id, config, reserved = c_items(config), path = Sys.getenv("R_KITEMS_PATH")) {

  moduleServer(id, function(input, output, session) {

    # namespace
    ns <- NS(id)

    # module return value
    # will hold the new config
    rv <- reactiveValues()


    # //////////////////////////////////////////////////////////////////////////
    # Display wizard

    showModal(
      modalDialog(
        title = "Import",
        admin_import_ui(id),
        footer = tagList(modalButton(label = "Dismiss"),
                         shinyjs::disabled(
                           actionButton(inputId = ns("import_btn"), label = "Import")))))


    # //////////////////////////////////////////////////////////////////////////
    # Wizard logic

    # -- step 1

    # rules
    observeEvent(input$import_id, {

      shinyjs::html(id = "import_id_valid",
                    html = if(input$import_id == "")
                      ""
                    else if(grepl('[^[:alnum:]]', input$import_id))
                      paste(span(class = "text-danger", icon("circle-chevron-right"), "This name is not valid."))
                    else if(input$import_id %in% reserved)
                      paste(span(class = "text-warning", icon("circle-chevron-right"), "This name already exist!"))
                    else
                      paste(span(class = "text-success-emphasis", icon("circle-chevron-right"), "This name is valid.")))

    })

    # navigation
    observeEvent(input$next_1, {

      # checks
      req(input$import_id != "",
          !input$import_id %in% reserved,
          !grepl('[^[:alnum:]]', input$import_id))

      bslib::nav_select(id = "import", selected = "step_2")

    })


    # -- step 2

    # navigation (next)
    observeEvent(input$next_2, {

      # check non empty uri
      req(input$import_file$datapath)

      # read top lines
      tmp <- readr::read_delim(file = input$import_file$datapath,
                               n_max = 10,
                               show_col_types = F)

      # get numeric cols without duplicated values
      tmp <- tmp |> dplyr::select(dplyr::where(is.numeric))
      cols_cand <- names(tmp)[sapply(tmp, \(x) anyDuplicated(stats::na.omit(x)) == 0)]

      # update input
      if(length(cols_cand)){
        updateSelectInput(inputId = "import_id_col",
                          choices = cols_cand,
                          selected = if("id" %in% cols_cand) "id")
        bslib::nav_select(id = "import", selected = "step_3")
      } else {
        shinyjs::enable(id = "import_btn")
        bslib::nav_select(id = "import", selected = "step_4")}

    })

    # navigation (prev)
    observeEvent(input$prev_2,
                 bslib::nav_select(id = "import", selected = "step_1"))


    # -- step 3

    # enable / disable import_id_force
    observeEvent(input$import_id_col, {

      if(input$import_id_col == "id")
        shinyjs::enable(id = "import_id_force")
      else {
        updateCheckboxInput(inputId = "import_id_force", value = F)
        shinyjs::disable(id = "import_id_force")}

    })

    # navigation (next)
    observeEvent(input$next_3, {

      # enable confirm
      shinyjs::enable(id = "import_btn")
      bslib::nav_select(id = "import", selected = "step_4")})

    # navigation (prev)
    observeEvent(input$prev_3,
                 bslib::nav_select(id = "import", selected = "step_2"))


    # -- step 4 (confirm import)

    # build summary
    output$summary <- renderUI(
      tagList(
        p("Create item group with the following parameters:"),
        tags$ul(
          tags$li("Item id =", span(class = "text-primary", input$import_id)),
          tags$li("Description =", if(isTruthy(input$import_desc)) span(class = "text-primary", input$import_desc)),
          tags$li("Data source =", span(class = "text-primary", input$import_file$name)),
          if(isTruthy(input$import_id_col))
            tags$li("Id column =", span(class = "text-primary", input$import_id_col), if(input$import_id_force) "(force compute)"))))

    # confirm import
    observeEvent(input$import_btn, {

      req(input$import_id, input$import_file)
      removeModal()

      # secure
      tryCatch({

        # do import
        # skip_save because reactive triggers auto save
        cfg <- import(config = config,
                      item_id = input$import_id,
                      file = input$import_file$datapath,
                      col_id = if(isTruthy(input$import_id_col)) input$import_id_col,
                      force_id = input$import_id_force,
                      skip_save = TRUE,
                      path = path,
                      show_col_types = F)

        # update return value
        rv$id <- input$import_id
        rv$config <- cfg

        # notify
        showNotification(paste("Item group", input$import_id, "has been created."),
                         type = "message")

      }, error = function(e) {

        showNotification("Import failed.", type = "error")
        warning(paste("Import failed. \nError =", conditionMessage(e)), call. = F)})

    }, ignoreInit = T, once = T)


    # //////////////////////////////////////////////////////////////////////////
    # module return value

    reactive(
      list(id = rv$id,
           config = rv$config))

  })

}
