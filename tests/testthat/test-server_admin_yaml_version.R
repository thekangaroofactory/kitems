
# //////////////////////////////////////////////////////////////////////////////
# Use case:
# When admin console is started older/newer YAML file.

# -- older
create_testdata()
yaml <- config_read(testdata_path)
yaml$version <- "0.8.0"
config_write(yaml)

# -- test
test_that("admin_server yaml older version works", {

  # -- module server call
  testServer(admin_server, {

    expect_identical(config()$version, as.character(packageVersion("kitems")))

  })

})


# -- newer
yaml <- config_read(testdata_path)
yaml$version <- "0.8.2"
config_write(yaml)

# -- test
test_that("admin_server yaml newer version works", {

  # -- module server call
  testServer(admin_server, {

    # note : it's weird because I would expect the reactive not to be set
    # see in codecov if lines are covered
    expect_identical(config()$version, "0.8.2")

  })

})


clean_all()
