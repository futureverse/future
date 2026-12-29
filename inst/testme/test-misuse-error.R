#' @tags misuse
#' @tags value
#' @tags sequential

library(future)

message("*** value() - run-time errors take precedence over misuse errors ...")

plan(sequential)

oopts <- options(
  future.globalenv.onMisuse = "error",
  future.connections.onMisuse = "error",
  future.devices.onMisuse = "error",
  future.defaultDevice.onMisuse = "error",
  future.rng.onMisuse = "error"
)

make_future <- list(
  globalenv = function(fail) {
    future({ assign(".future_test_misuse", 42, envir = globalenv()); if (fail) stop("boom"); 1 })
  },
  connections = function(fail) {
    ## Return connection, to avoid it being garbage collected, and thereby
    ## closed, before the check for misuse
    future({ con <- textConnection("abc"); if (fail) stop("boom"); structure(1, con = con) })
  },
  devices = function(fail) {
    future({ grDevices::pdf(NULL); if (fail) stop("boom"); 1 })
  },
  rng = function(fail) {
    future({ sample(2); if (fail) stop("boom"); 1 })
  }
)

## Close anything that was left open by the above futures
cleanup <- local({
  cons <- getAllConnections()
  devs <- grDevices::dev.list()
  function() {
    for (idx in setdiff(getAllConnections(), cons)) close(getConnection(idx))
    for (dev in setdiff(grDevices::dev.list(), devs)) grDevices::dev.off(dev)
    rm(list = intersect(".future_test_misuse", ls(envir = globalenv(), all.names = TRUE)), envir = globalenv())
  }
})

for (name in names(make_future)) {
  message(sprintf("- %s ...", name))

  ## Misuse only
  f <- make_future[[name]](fail = FALSE)
  res <- tryCatch(value(f), error = identity)
  cleanup()
  print(res)
  stopifnot(inherits(res, "FutureError"))

  ## Misuse and a run-time error
  f <- make_future[[name]](fail = TRUE)
  res <- tryCatch(value(f), error = identity)
  res2 <- value(f, signal = FALSE)
  cleanup()
  print(res)
  stopifnot(
    inherits(res, "simpleError"),
    identical(conditionMessage(res), "boom"),
    identical(conditionMessage(res2), "boom")
  )

  message(sprintf("- %s ... DONE", name))
}

message("- run-time error and misuse warning")
options(future.devices.onMisuse = "warning")
f <- make_future[["devices"]](fail = TRUE)
warnings <- list()
res <- withCallingHandlers({
  tryCatch(value(f), error = identity)
}, warning = function(w) {
  warnings <<- c(warnings, list(w))
  invokeRestart("muffleWarning")
})
cleanup()
stopifnot(
  identical(conditionMessage(res), "boom"),
  length(warnings) == 1L,
  inherits(warnings[[1]], "FutureWarning")
)

options(oopts)

message("*** value() - run-time errors take precedence over misuse errors ... DONE")
