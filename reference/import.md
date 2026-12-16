# Import

Import external file as a new item group.

## Usage

``` r
import(
  config,
  item_id,
  file,
  col_id = NULL,
  force_id = FALSE,
  skip_save = FALSE,
  path = Sys.getenv("R_KITEMS_PATH"),
  ...
)
```

## Arguments

- config:

  the YAML config of the project.

- item_id:

  the id of the item group to create.

- file:

  the file to import (passed to readr::read_delim()).

- col_id:

  an optional column name for the id.

- force_id:

  if the id column should be computed anyway (see details).

- skip_save:

  if saving the YAML config should be skipped.

- path:

  optional, the path where to store the item file.

- ...:

  additional arguments to pass to readr::read_delim()

## Value

the updated YAML config (invisibly)

## Details

When `force_id` is TRUE, then any existing 'id' column will be
overwritten with new unique ids. This parameter will be ignored when
`col_id` is provided.

If provided, `col_id` must be the name of a 'numeric' column.

`skip_save` is useful when the YAML config object is stored in a
reactive object that triggers some sort of auto save. This is the case
within the Admin Console.

## See also

[`readr::read_delim()`](https://readr.tidyverse.org/reference/read_delim.html)

## Examples

``` r
if (FALSE) { # \dontrun{
# assuming R_KITEMS_PATH is set
import(config = c_create("test"), item_id = "foo", file = "./data.csv")
} # }
```
