#' @tags requestNode
#' @tags cluster
#' @tags skip_on_cran

library(future)

message("*** requestNode() ...")

message("*** requestNode() - exceptions ...")

workers <- makeClusterPSOCK(2L)
print(workers)

res <- tryCatch({
  requestNode(function() {}, workers = workers, timeout = -1.0)
}, error = identity)
stopifnot(inherits(res, "error"))

res <- tryCatch({
  requestNode(function() {}, workers = workers, alpha = 0)
}, error = identity)
stopifnot(inherits(res, "error"))

parallel::stopCluster(workers)

message("*** requestNode() - exceptions ... DONE")

message("*** requestNode() - timeout ...")

plan(cluster, workers = "localhost")
f <- future({ Sys.sleep(0.2); 1 })

res <- tryCatch({
  requestNode(function() { }, workers = f$workers, timeout = 0.5, delta = 0.1)
}, error = identity)
stopifnot(inherits(res, "error"))

v <- value(f)
print(v)
stopifnot(v == 1L)

plan(sequential)

message("*** requestNode() - timeout ... DONE")

message("*** requestNode() - timeout when workers occupied ...")

ovalue <- options(future.wait.timeout = 0.5)
plan(cluster, workers = 1L)

f1 <- future({ Sys.sleep(2); 42 })

res <- tryCatch(future(1), error = identity)
print(res)
stopifnot(inherits(res, "FutureError"))

plan(sequential)
options(ovalue)

message("*** requestNode() - timeout when workers occupied ... DONE")

message("*** requestNode() - no timeout when last poll frees a worker ...")

plan(cluster, workers = 1L)
f <- future(42)

## Collecting the future frees the only worker, but not until after the timeout
idx <- future:::requestNode(function() value(f), backend = plan("backend"), timeout = 0, delta = 0.1, alpha = 1.0)
print(idx)
stopifnot(idx == 1L)

plan(sequential)

message("*** requestNode() - no timeout when last poll frees a worker ... DONE")

message("*** requestNode() ... DONE")
