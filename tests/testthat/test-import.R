
# prepare
create_testdata()
write.csv(data.frame(id = 1, comment = "dummy"),
          file = file.path(testdata_path_base, "data.csv"),
          quote = FALSE,
          row.names = F)


# test
test_that("import works", {

  # missing column
  expect_error(
    import(config = c_create("test"),
           item_id = "foo",
           file = file.path(testdata_path_base, "data.csv"),
           col_id = "dummy",
           show_col_types = FALSE))

  # baseline
  cfg <- import(config = c_create("test"),
                item_id = "foo",
                file = file.path(testdata_path_base, "data.csv"),
                show_col_types = FALSE)
  expect_type(cfg, "list")
  expect_true(file.exists(file.path(testdata_path_base, "_kitems.yml")))
  expect_true(file.exists(file.path(testdata_path, "foo_items.csv")))

  # duplicated id
  write.csv(data.frame(id = c(1, 1), comment = c("dummy", "dummy")),
            file = file.path(testdata_path_base, "data.csv"),
            row.names = F,
            quote = FALSE)
  expect_error(
    import(config = c_create("test"),
                item_id = "foo",
                file = file.path(testdata_path_base, "data.csv"),
                show_col_types = FALSE))

})

clean_all()
