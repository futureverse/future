#' @tags cancel resolved
#' @tags detritus-files
#' @tags detritus-connections
#' @tags multisession multicore cluster

## A canceled, but not interrupted, future runs until it is done. When its
## result is collected, it should be discarded without signaling an error,
## except when the user asks for its value.

library(future)
options(future.debug = FALSE)

logfile <- tempfile(fileext = ".log")
stopfile <- tempfile(fileext = ".stop")

count <- function() {
  if (!file_test("-f", logfile)) return(0L)
  length(readLines(logfile))
}

wait_until_started <- function(timeout = 30) {
  t_max <- Sys.time() + timeout
  while (count() == 0L) {
    if (Sys.time() > t_max) stop("Future did not start in time")
    Sys.sleep(0.05)
  }
}

wait_until_resolved <- function(f, timeout = 30) {
  t_max <- Sys.time() + timeout
  while (!resolved(f)) {
    if (Sys.time() > t_max) stop("Future was not resolved in time")
    Sys.sleep(0.05)
  }
}

## Launch a future that keeps a worker busy until told to stop
launch_blocker <- function() {
  future({
    t_max <- Sys.time() + 30
    while (!file.exists(stopfile) && Sys.time() < t_max) Sys.sleep(0.05)
    2L
  })
}

## Stop the above future and get its value
stop_blocker <- function(f) {
  file.create(stopfile)
  v <- value(f)
  file.remove(stopfile)
  v
}

canceled_future <- function(interrupt) {
  if (file_test("-f", logfile)) file.remove(logfile)
  f <- future({
    cat("f\n", file = logfile, append = TRUE)
    Sys.sleep(0.5)
    message("a message")
    signalCondition(structure(
      class = c("immediateCondition", "condition"),
      list(message = "an immediate condition", call = NULL)
    ))
    42L
  })
  wait_until_started()
  cancel(f, interrupt = interrupt)
  stopifnot(f[["state"]] == "canceled")
  f
}

assert_canceled <- function(f) {
  stopifnot(f[["state"]] == "canceled")
  for (fcn in list(value, result)) {
    v <- tryCatch(fcn(f), error = identity)
    stopifnot(
      inherits(v, "FutureCanceledError"),
      f[["state"]] == "canceled",
      count() == 1L
    )
  }
}

## A sequential future is resolved already when created, so there is
## nothing to cancel
strategies <- setdiff(supportedStrategies(), "sequential")

for (strategy in strategies) {
  message(sprintf("plan('%s') ...", strategy))
  plan(strategy, workers = 2L)

  for (interrupt in c(FALSE, TRUE)) {
    message(sprintf("- resolved() after cancel(f, interrupt = %s)", interrupt))
    f <- canceled_future(interrupt)
    wait_until_resolved(f)
    stopifnot(resolved(f))
    assert_canceled(f)
    stopifnot(nbrOfFreeWorkers() == 2L)

    message(sprintf("- value() after cancel(f, interrupt = %s)", interrupt))
    f <- canceled_future(interrupt)
    assert_canceled(f)
    stopifnot(nbrOfFreeWorkers() == 2L)

    message(sprintf("- launching another future after cancel(f, interrupt = %s)", interrupt))
    f <- canceled_future(interrupt)
    f2 <- launch_blocker()
    ## Collecting a canceled future produces a warning
    v <- suppressWarnings(value(future(3L)))
    stopifnot(identical(v, 3L))
    assert_canceled(f)
    stopifnot(identical(stop_blocker(f2), 2L))
    stopifnot(nbrOfFreeWorkers() == 2L)
  }

  message("- value() on a list with a canceled future and a running one")
  f1 <- canceled_future(interrupt = FALSE)
  f2 <- future({ Sys.sleep(3.0); 2L })
  v <- tryCatch(value(list(f1, f2)), error = identity)
  print(class(v))
  stopifnot(inherits(v, "FutureCanceledError"))
  ## An error in one future cancels the remaining ones
  stopifnot(f2[["state"]] == "canceled")
  stopifnot(nbrOfFreeWorkers() == 2L)

  message(sprintf("plan('%s') ... done", strategy))
}

file.remove(logfile)

message("Shut down future backend")
plan(sequential)
gc()
