#' @tags reset
#' @tags sequential multisession multicore

## A future dropped by value(..., drop = TRUE) no longer has an expression.
## It can therefore not be relaunched, which means it cannot be reset.

library(future)
options(future.debug = FALSE)

assert_dropped <- function(f) {
  v <- tryCatch(value(f), error = identity)
  stopifnot(inherits(v, "FutureDroppedError"))
}

message("*** reset() on dropped futures ...")

for (strategy in supportedStrategies()) {
  message(sprintf("- plan('%s') ...", strategy))
  plan(strategy)

  message("  - single future")
  f <- future(42L)
  stopifnot(identical(value(f, drop = TRUE), 42L))
  assert_dropped(f)

  res <- tryCatch(reset(f), error = identity)
  print(res)
  stopifnot(inherits(res, "FutureDroppedError"))

  ## The future is unchanged
  assert_dropped(f)

  message("  - list and environment of futures")
  fs <- lapply(1:2, FUN = function(ii) future(ii))
  stopifnot(identical(value(fs, drop = TRUE), list(1L, 2L)))
  res <- tryCatch(reset(fs), error = identity)
  stopifnot(inherits(res, "FutureDroppedError"))
  res <- tryCatch(reset(list2env(list(a = fs[[1]]))), error = identity)
  stopifnot(inherits(res, "FutureDroppedError"))
  lapply(fs, FUN = assert_dropped)

  message("  - dropping an already dropped future is not a reset")
  f <- future(42L)
  value(f, drop = TRUE)
  v0 <- tryCatch(value(f, signal = FALSE), error = identity)
  v <- tryCatch(value(f, signal = FALSE, drop = TRUE), error = identity)
  stopifnot(identical(class(v), class(v0)))
  if (inherits(v, "error")) {
    stopifnot(identical(conditionMessage(v), conditionMessage(v0)))
  }
  assert_dropped(f)

  message("  - futures that are not dropped can still be reset")
  f <- future(42L)
  stopifnot(identical(value(f), 42L))
  f <- reset(f)
  stopifnot(identical(value(f), 42L))

  message(sprintf("- plan('%s') ... done", strategy))
} ## for (strategy ...)

message("*** reset() on dropped futures ... DONE")

plan(sequential)
