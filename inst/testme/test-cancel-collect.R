#' @tags cancel interrupt
#' @tags detritus-files
#' @tags detritus-connections
#' @tags multisession multicore

## Canceled and interrupted futures should stay canceled and interrupted
## also when they are collected in order to free up a worker for another
## future. They must not be reset, because then they would be re-evaluated.

library(future)
options(future.debug = FALSE)

logfile <- tempfile(fileext = ".log")
stopfile <- tempfile(fileext = ".stop")

## Number of times the future of interest has been evaluated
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

## Launch a future that needs the worker of another future
launch_another <- function() {
  ## Collecting a canceled or interrupted future produces a warning
  suppressWarnings(value(future(42L)))
}

strategies <- setdiff(supportedStrategies(), c("sequential", "cluster"))

for (strategy in strategies) {
  message(sprintf("plan('%s') ...", strategy))
  plan(strategy, workers = 2L)

  message("- canceled future")
  f1 <- future({
    cat("f1\n", file = logfile, append = TRUE)
    ## Only the first evaluation has to be long enough to be canceled
    if (length(readLines(logfile)) == 1L) Sys.sleep(5.0)
    1L
  })
  f2 <- launch_blocker()
  wait_until_started()
  cancel(f1)
  stopifnot(f1[["state"]] == "canceled")

  v <- launch_another()
  stopifnot(identical(v, 42L))
  stopifnot(f1[["state"]] == "canceled")

  v <- tryCatch(value(f1), error = identity)
  print(class(v))
  stopifnot(
    inherits(v, "FutureCanceledError"),
    f1[["state"]] == "canceled",
    count() == 1L
  )

  ## The worker was released
  stopifnot(identical(stop_blocker(f2), 2L))
  stopifnot(nbrOfFreeWorkers() == 2L)

  ## Resetting it explicitly is still possible
  f1 <- reset(f1)
  stopifnot(identical(value(f1), 1L), count() == 2L)
  file.remove(logfile)

  message("- future whose worker terminated")
  f1 <- future({
    cat("f1\n", file = logfile, append = TRUE)
    tools::pskill(Sys.getpid())
    Sys.sleep(5.0)
  })
  f2 <- launch_blocker()
  wait_until_started()
  
  ## Give the worker time to terminate
  ## a 'multicore' future whose worker is about to terminate
  ## might produce another type of FutureError
  Sys.sleep(1.0)

  v <- launch_another()
  stopifnot(identical(v, 42L))
  stopifnot(f1[["state"]] == "interrupted")

  v <- tryCatch(value(f1), error = identity)
  print(class(v))
  stopifnot(
    inherits(v, "FutureInterruptError"),
    !inherits(v, "FutureCanceledError"),
    f1[["state"]] == "interrupted",
    count() == 1L
  )

  ## The worker was released
  stopifnot(identical(stop_blocker(f2), 2L))
  stopifnot(nbrOfFreeWorkers() == 2L)
  file.remove(logfile)

  message(sprintf("plan('%s') ... done", strategy))
}

message("Shut down future backend")
plan(sequential)
gc()
