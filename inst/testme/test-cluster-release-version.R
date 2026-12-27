#' @tags cluster
#' @tags nested
#' @tags detritus-files
#' @tags detritus-connections
#' @tags skip_on_cran

## Assert that futures, including nested ones, work when the parent R session
## runs this version of 'future' and the workers run the CRAN release.

library(future)
options(future.debug = FALSE)

message("*** Workers running the CRAN release of 'future' ...")

## Install the CRAN release of 'future' to a temporary library. All of its
## dependencies are picked up from the regular library paths.
install_future_release <- function(lib) {
  dir.create(lib, recursive = TRUE, showWarnings = FALSE)
  repos <- getOption("repos")
  if (length(repos) == 0L || "@CRAN@" %in% repos) {
    repos <- c(CRAN = "https://cloud.r-project.org")
  }
  tryCatch({
    utils::install.packages("future", lib = lib, repos = repos, dependencies = FALSE, quiet = TRUE)
  }, warning = function(w) {
    message("install.packages() warning: ", conditionMessage(w))
  }, error = function(e) {
    message("install.packages() error: ", conditionMessage(e))
  })
  utils::file_test("-d", file.path(lib, "future"))
}

lib <- file.path(tempdir(), "future-release")

if (covr_testing) {
  ## When covr is used, workers always use the version of 'future' being tested
  message("SKIP: Not supported when running covr")
} else if (!install_future_release(lib)) {
  message("SKIP: Failed to install the CRAN release of 'future'")
} else {
  release <- as.character(utils::packageVersion("future", lib.loc = lib))
  message("Version of 'future' on parent: ", utils::packageVersion("future"))
  message("Version of 'future' on worker: ", release)

  libs <- gsub("\\", "/", c(lib, .libPaths()), fixed = TRUE)
  cl <- parallelly::makeClusterPSOCK(1L, rscript_libs = libs)

  tests <- list(
    "non-nested future" = function() {
      plan(cluster, workers = cl)
      f <- future(42L)
      value(f)
    },

    "nested future() with default plan" = function() {
      plan(cluster, workers = cl)
      f <- future({ value(future(42L)) }, packages = "future")
      value(f)
    },

    "nested %<-% with default plan" = function() {
      plan(cluster, workers = cl)
      f <- future({ a %<-% 42L; a }, packages = "future")
      value(f)
    },

    "nested future() with explicit sequential plan" = function() {
      plan(list(tweak(cluster, workers = cl), sequential))
      f <- future({ value(future(42L)) }, packages = "future")
      value(f)
    },

    "nested future() with tweaked multisession plan" = function() {
      plan(list(tweak(cluster, workers = cl), tweak(multisession, workers = I(2L))))
      f <- future({
        v <- value(future(42L))
        plan(sequential)  ## shut down nested workers
        v
      }, packages = "future")
      value(f)
    }
  )

  failed <- character(0L)
  tryCatch({
    ## Assert that the worker indeed runs the release version
    plan(cluster, workers = cl)
    f <- future(as.character(utils::packageVersion("future")))
    stopifnot(identical(value(f), release))

    for (name in names(tests)) {
      message(sprintf("- %s ...", name))
      res <- tryCatch(tests[[name]](), error = identity)
      if (identical(res, 42L)) {
        message(sprintf("- %s ... OK", name))
      } else {
        print(res)
        failed <- c(failed, name)
        message(sprintf("- %s ... FAILED", name))
      }
    }
  }, finally = {
    plan(sequential)
    parallel::stopCluster(cl)
  })

  if (length(failed) > 0L) {
    stop(sprintf("Parent running 'future' %s and worker running 'future' %s are incompatible: %s", utils::packageVersion("future"), release, paste(sQuote(failed), collapse = ", ")))
  }
}

unlink(lib, recursive = TRUE)

message("*** Workers running the CRAN release of 'future' ... DONE")
