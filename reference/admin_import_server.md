# Import Module Server

Import Module Server

## Usage

``` r
admin_import_server(
  id,
  config,
  reserved = c_items(config),
  path = Sys.getenv("R_KITEMS_PATH")
)
```

## Arguments

- id:

  the id of the module.

- config:

  the YAML config of the project.

- reserved:

  an optional list of reserved names (see details).

- path:

  an optional path where to store the imported data.

## Value

a reactive reference (holding the new config after import)

## Details

By default, `reserved` is extracted from the `config` existing items.

## Examples

``` r
if (FALSE) { # \dontrun{
admin_import_server(id = "import", config = c_create(project = "test"))
} # }
```
