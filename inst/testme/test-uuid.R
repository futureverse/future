#' @tags utils-internal session_uuid

library(future)
session_uuid <- future:::session_uuid

message("*** session_uuid() ...")

id0 <- session_uuid()
print(id0)

## Reset session UUID (hack)
environment(session_uuid)$uuids <- list()

id <- session_uuid()
print(id)
stopifnot(id != id0)

r0 <- attr(id0, "source")[["random"]]
r1 <- attr(id, "source")[["random"]]
stopifnot(
  is.integer(r0), length(r0) == 1L, !is.na(r0), r0 >= 1L,
  is.integer(r1), length(r1) == 1L, !is.na(r1), r1 >= 1L,
  !(r0 == .Machine[["integer.max"]] && r1 == .Machine[["integer.max"]])
)

## Assert that forked child processes get a unique session id
## Issue: https://github.com/futureverse/future/issues/187
if (parallelly::supportsMulticore()) {
  plan(multicore, workers = 2L)
  fs <- lapply(1:2, FUN = function(i) {
    future({
      session_uuid()
    })
  })
  ids <- unlist(value(fs))
  print(ids)
  stopifnot(all(ids != id), length(unique(ids)) == 2L)
}

message("*** session_uuid() ... DONE")

