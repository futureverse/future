#' @tags misuse
#' @tags value
#' @tags sequential

library(future)

message("*** value() - report on misuse only once ...")

plan(sequential)

oopts <- options(
  future.globalenv.onMisuse = "warning",
  future.connections.onMisuse = "warning",
  future.devices.onMisuse = "warning",
  future.defaultDevice.onMisuse = "warning",
  future.rng.onMisuse = "warning",
  future.globals.onReference = "ignore"
)

count_warnings <- function(expr) {
  count <- 0L
  withCallingHandlers(expr, warning = function(w) {
    count <<- count + 1L
    invokeRestart("muffleWarning")
  })
  count
}

make_future <- list(
  globalenv = function() {
    future({ assign(".future_test_misuse", 42, envir = globalenv()); 1 })
  },
  connections = function() {
    ## Return connection, to avoid it being garbage collected, and thereby
    ## closed, before the check for misuse
    future({ con <- textConnection("abc"); structure(1, con = con) })
  },
  devices = function() {
    future({ grDevices::pdf(NULL); 1 })
  },
  rng = function() {
    future({ sample(2); 1 })
  },
  reference = function() {
    future(textConnection("abc"))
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

  ## Both the 'connections' and the 'reference' futures return a connection.
  ## Report on it either as a misuse or as a non-exportable object
  is_ref <- (name == "reference")
  options(
    future.connections.onMisuse = if (is_ref) "ignore" else "warning",
    future.globals.onReference = if (is_ref) "warning" else "ignore"
  )

  f <- make_future[[name]]()
  counts <- vapply(1:3, FUN = function(ii) count_warnings(value(f)), FUN.VALUE = NA_integer_)
  cleanup()
  print(counts)
  stopifnot(identical(counts, c(1L, 1L, 1L)))

  f <- make_future[[name]]()
  count <- count_warnings(value(list(f)))
  cleanup()
  print(count)
  stopifnot(count == 1L)

  message(sprintf("- %s ... DONE", name))
}

message("- misuse is reported also after reset()")
f <- make_future[["rng"]]()
stopifnot(count_warnings(value(f)) == 1L)
f <- reset(f)
stopifnot(count_warnings(value(f)) == 1L)

options(oopts)

message("*** value() - report on misuse only once ... DONE")
