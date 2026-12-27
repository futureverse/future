#' @tags cancel reset
#' @tags detritus-files
#' @tags multisession multicore cluster

## reset() on a canceled future must wait for its parallel worker to be done,
## and release it. If not, later futures and plan() fail.

library(future)
options(future.debug = FALSE)

strategies <- c(setdiff(supportedStrategies(), "sequential"), "cluster")

message("*** reset() on canceled futures ...")

for (strategy in strategies) {
  message(sprintf("- plan('%s') ...", strategy))
  if (strategy == "sequential") {
    plan(sequential)
  } else if (strategy == "cluster") {
    ## Does not interrupt futures by default
    plan(cluster, workers = rep("localhost", times = 2L))
  } else {
    plan(strategy, workers = 2L)
  }
  nworkers <- nbrOfWorkers()

  for (interrupt in c(TRUE, FALSE)) {
    for (query in c("none", "resolved")) {
      message(sprintf("  - interrupt = %s, query = '%s'", interrupt, query))
      file <- tempfile()
      f <- future({
        ## Be slow only the first time
        if (!file.exists(file)) Sys.sleep(0.3)
        cat("done\n", file = file, append = TRUE)
        42L
      })
      cancel(f, interrupt = interrupt)
      if (query == "resolved") resolved(f)

      f <- reset(f)
      stopifnot(identical(f[["state"]], "created"))

      ## If not interrupted, then reset() waited for the future to complete
      if (!interrupt) stopifnot(file.exists(file))

      ## The worker has been released
      stopifnot(nbrOfFreeWorkers() == nworkers)

      ## All workers can be used, and the future can be relaunched
      fs <- lapply(1:2, FUN = function(ii) future(ii))
      stopifnot(identical(value(fs), list(1L, 2L)))
      stopifnot(identical(value(f), 42L))
      stopifnot(nbrOfFreeWorkers() == nworkers)
      unlink(file)
    } ## for (query ...)
  } ## for (interrupt ...)

  message("  - list of canceled futures")
  fs <- lapply(1:2, FUN = function(ii) future({ Sys.sleep(0.3); ii }))
  cancel(fs, interrupt = FALSE)
  fs <- reset(fs)
  stopifnot(nbrOfFreeWorkers() == nworkers)
  stopifnot(identical(value(fs), list(1L, 2L)))

  message("  - canceled before being launched")
  f <- future(42L, lazy = TRUE)
  cancel(f)
  f <- reset(f)
  stopifnot(identical(value(f), 42L))

  message("  - reset after plan() has changed")
  f <- future({ Sys.sleep(0.3); 42L })
  cancel(f)
  plan(sequential)
  f <- reset(f)
  stopifnot(identical(value(f), 42L))

  message(sprintf("- plan('%s') ... done", strategy))
} ## for (strategy ...)

message("*** reset() on canceled futures ... DONE")

plan(sequential)
