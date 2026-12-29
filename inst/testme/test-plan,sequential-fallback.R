#' @tags plan
#' @tags sequential multisession multicore

library(future)

message("*** plan() - arguments are respected when falling back to sequential ...")

## With a single worker, multisession and multicore fall back to sequential
large <- rnorm(1e4)
for (strategy in c("multisession", "multicore")) {
  message(sprintf("- plan('%s', workers = 1L) ...", strategy))

  ## Defaults
  plan(strategy, workers = 1L)
  backend <- plan("backend")
  stopifnot(
    inherits(backend, "SequentialFutureBackend"),
    identical(backend[["maxSizeOfObjects"]], +Inf),
    identical(backend[["gc"]], FALSE),
    identical(backend[["interrupts"]], TRUE)
  )
  f <- future(length(large))
  stopifnot(value(f) == length(large))

  ## Non-default arguments
  plan(strategy, workers = 1L, maxSizeOfObjects = 1000, gc = TRUE, interrupts = FALSE)
  backend <- plan("backend")
  stopifnot(
    inherits(backend, "SequentialFutureBackend"),
    identical(backend[["maxSizeOfObjects"]], 1000),
    identical(backend[["gc"]], TRUE),
    identical(backend[["interrupts"]], FALSE)
  )

  ## Too large globals are detected
  res <- tryCatch({
    f <- future(length(large))
    value(f)
  }, error = identity)
  print(res)
  stopifnot(
    inherits(res, "FutureError"),
    grepl("exceeds", conditionMessage(res))
  )

  ## Small globals still work
  small <- 42L
  f <- future(small)
  stopifnot(identical(value(f), small))

  plan(sequential)
  message(sprintf("- plan('%s', workers = 1L) ... done", strategy))
} ## for (strategy ...)

message("*** plan() - arguments are respected when falling back to sequential ... DONE")
