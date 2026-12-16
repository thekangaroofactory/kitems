# Check Config

Check YAML config structure & content

## Usage

``` r
config_check(config, item = NULL, path = Sys.getenv("R_KITEMS_PATH"))
```

## Arguments

- config:

  a config list

- item:

  an optional item id

- path:

  an optional path

## Value

a list

## Details

The function will return a list of problems or an empty list. Each
problem has a type (note, warning or error) and a message. Errors are
most likely to prevent the package from working properly. Warnings may
affect the behavior. Notes are here for information but should not
affect the behavior.

When `item` is NULL, all items are checked. Provide the targeted id to
limit check to a specific item.

By default, path is initialized with the `R_KITEMS_PATH` environment
variable.

## Examples

``` r
if (FALSE) { # \dontrun{
config_check(config)
} # }
```
