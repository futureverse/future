#' @tags multicore
#' @tags worker-killed
#' @tags detritus-files

## A multicore future whose forked worker terminates abruptly should always
## produce a FutureInterruptError and release its worker. This used to depend
## on whether the process was still around when its result was queried.

library(future)
options(future.debug = FALSE)

message("*** multicore() - crashing workers ...")

## Terminate the current worker abruptly. The connection to the main R
## process is closed slightly before the process is gone. This happens also
## by itself, but then the time in between is very short.
crash <- function(delay = 0.5) {
  ns <- asNamespace("parallel")
  fd <- .Call(get("C_mc_master_fd", envir = ns))
  get("closeFD", envir = ns)(fd)
  Sys.sleep(delay)
  tools::pskill(Sys.getpid())
  Sys.sleep(10.0)
}

## IMPORTANT: Skip when testing with 'covr', because killing a worker may
## truncate its 'covr' trace file, which in turn breaks the coverage merge
if (!covr_testing && parallelly::supportsMulticore() && parallelly::availableCores("multicore") >= 2L) {
  plan(multicore, workers = 2L)
  stopifnot(nbrOfFreeWorkers() == 2L)

  message("- value() on a future whose worker terminates")
  for (kk in 1:3) {
    f <- future(crash())
    ## NOTE: parallel::mccollect() warns that there is no result
    v <- suppressWarnings(tryCatch(value(f), error = identity))
    print(class(v))
    stopifnot(
      inherits(v, "FutureInterruptError"),
      f[["state"]] == "interrupted",
      nbrOfFreeWorkers() == 2L
    )
  }

  message("- launching another future that needs the worker")
  logfile <- tempfile(fileext = ".log")
  f1 <- future({
    cat("f1\n", file = logfile, append = TRUE)
    crash()
  })
  f2 <- future({ Sys.sleep(3.0); 2L })
  v <- suppressWarnings(value(future(3L)))
  stopifnot(identical(v, 3L))
  v <- suppressWarnings(tryCatch(value(f1), error = identity))
  print(class(v))
  stopifnot(
    inherits(v, "FutureInterruptError"),
    f1[["state"]] == "interrupted",
    ## Must not be re-evaluated
    length(readLines(logfile)) == 1L
  )
  stopifnot(identical(value(f2), 2L))
  stopifnot(nbrOfFreeWorkers() == 2L)
  file.remove(logfile)

  plan(sequential)
}

message("*** multicore() - crashing workers ... DONE")
