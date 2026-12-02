#' @tags cancel
#' @tags detritus-files
#' @tags detritus-connections
#' @tags multisession multicore

library(future)
options(future.debug = FALSE)

## A sequential future is resolved already when created, so there is
## nothing to cancel
strategies <- setdiff(supportedStrategies(), "sequential")

for (strategy in strategies) {
  message(sprintf("plan('%s') ...", strategy))
  plan(strategy)

  n0 <- nbrOfFreeWorkers()

  ## Cancel a running future
  f <- future({ Sys.sleep(1.0); 42 })

  ## The future might be 'sequential', which is already resolved
  if (inherits(f, "UniprocessFuture")) {
    message("  - Skipping, because the future is resolved when created")
    next
  }

  stopifnot(!resolved(f))
  f <- cancel(f)

  ## Canceled futures always triggers a FutureCanceledError,
  ## regardless whether they were interrupted or not
  r <- tryCatch(result(f), error = identity)
  print(class(r))
  stopifnot(inherits(r, "FutureCanceledError"))
  stopifnot(f[["state"]] == "canceled")

  v <- tryCatch(value(f), error = identity)
  print(class(v))
  stopifnot(inherits(v, "FutureCanceledError"))
  stopifnot(f[["state"]] == "canceled")

  ## Canceled futures always release their workers
  stopifnot(nbrOfFreeWorkers() == n0)

  ## Shutting down the backend via plan(sequential) cancels active futures
  ## and resets the registry; querying value()/result() afterward must not
  ## fail with an internal registry-removal error
  f <- future({ Sys.sleep(5.0); 42 })
  plan(sequential)
  v <- tryCatch(value(f), error = identity)
  print(class(v))
  stopifnot(inherits(v, "FutureCanceledError"))

  ## Also test when a future has already finished before stopWorkers()
  ## resets the registry
  plan(strategy)
  f <- future(42L)
  while (!resolved(f)) Sys.sleep(0.05)
  plan(sequential)
  v <- tryCatch(value(f), error = identity)
  stopifnot(identical(v, 42L) || inherits(v, "FutureCanceledError"))

  message(sprintf("plan('%s') ... done", strategy))
}

message("Shut down future backend")
plan(sequential)
gc()
