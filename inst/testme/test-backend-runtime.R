#' @tags backend FutureRegistry
#' @tags sequential

library(future)

FutureRegistry <- future:::FutureRegistry

message("*** Total runtime of futures ...")

## Register and unregister a resolved future with modified time stamps
register <- function(started, finished) {
  backend <- plan("backend")
  f <- future(42)
  stopifnot(value(f) == 42)
  result <- f[["result"]]
  result["started"] <- list(started)
  result["finished"] <- list(finished)
  f[["result"]] <- result
  reg <- backend[["reg"]]
  FutureRegistry(reg, action = "add", future = f, earlySignal = FALSE)
  FutureRegistry(reg, action = "remove", future = f, earlySignal = FALSE)
}

get_runtime <- function() {
  as.numeric(plan("backend")[["runtime"]], units = "secs")
}

plan(sequential)

now <- Sys.time()
missing_time <- .POSIXct(NA_real_)

register(started = now, finished = now + 100)
runtime <- get_runtime()
print(runtime)
stopifnot(length(runtime) == 1L, is.finite(runtime), runtime >= 100)

message("- missing time stamps are ignored")
register(started = missing_time, finished = now)
register(started = now, finished = missing_time)
register(started = NULL, finished = now)
register(started = now, finished = NULL)
runtime2 <- get_runtime()
print(runtime2)
stopifnot(length(runtime2) == 1L, is.finite(runtime2), runtime2 >= runtime)

message("- later futures are still counted")
register(started = now, finished = now + 100)
runtime3 <- get_runtime()
print(runtime3)
stopifnot(length(runtime3) == 1L, is.finite(runtime3), runtime3 >= runtime2 + 100)

message("- print()")
out <- capture.output(print(plan("backend")))
print(out)
stopifnot(any(grepl("^Total runtime of futures: [0-9.]+ ", out)))

message("*** Total runtime of futures ... DONE")
