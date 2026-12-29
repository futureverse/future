#' @tags value resolved result reset
#' @tags cluster multicore

library(future)

message("*** Futures that failed to launch ...")

strategies <- "cluster"
if (supportsMulticore()) strategies <- c(strategies, "multicore")

nworkers <- 2L

for (strategy in strategies) {
  message(sprintf("- plan('%s') ...", strategy))

  ## Give up quickly, if all workers are busy
  oopts <- options(future.wait.timeout = 0.5, future.wait.interval = 0.1)
  plan(strategy, workers = nworkers)
  options(oopts)

  ## Occupy all workers until told otherwise
  done_file <- tempfile("done-")
  blockers <- lapply(seq_len(nworkers), FUN = function(ii) {
    future({
      t_max <- Sys.time() + 60
      while (!file.exists(done_file) && Sys.time() < t_max) Sys.sleep(0.1)
      ii
    })
  })

  ## This future cannot be launched
  f <- future(42L, lazy = TRUE)
  res <- tryCatch(value(f), error = identity)
  print(res)
  stopifnot(
    inherits(res, "FutureLaunchError"),
    grepl("TIMEOUT", conditionMessage(res))
  )

  ## The future is resolved, and the error is the same every time
  stopifnot(resolved(f))
  for (fcn in list(value, result, value)) {
    res2 <- tryCatch(fcn(f), error = identity)
    stopifnot(
      inherits(res2, "FutureLaunchError"),
      identical(conditionMessage(res2), conditionMessage(res))
    )
  }
  
  ## The other futures are not affected
  file.create(done_file)
  stopifnot(identical(value(blockers), as.list(seq_len(nworkers))))
  file.remove(done_file)

  ## The future can be relaunched
  f <- reset(f)
  stopifnot(identical(value(f), 42L))
  stopifnot(nbrOfFreeWorkers() == nworkers)

  plan(sequential)
  message(sprintf("- plan('%s') ... done", strategy))
} ## for (strategy ...)

message("*** Futures that failed to launch ... DONE")
