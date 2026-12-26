#' @tags plan
#' @tags detritus-files
#' @tags detritus-connections
#' @tags connections worker-termination
#' @tags multisession multicore cluster

## Futures launched on a backend that has since been shut down must not
## affect anything but themselves when queried. Specifically, R reuses the
## indices of closed connections, so a connection of an old worker might now
## be used by someone else.

library(future)
options(future.debug = FALSE)

get_connections <- future:::get_connections
diff_connections <- future:::diff_connections

## Get the cluster node of a future, if any
get_node <- function(f) {
  if (!inherits(f, "ClusterFuture")) return(NULL)
  plan("backend")[["workers"]][[f[["node"]]]]
}

wait_until_terminated <- function(node, timeout = 30) {
  if (is.null(node)) {
    ## Forked processes are interrupted and terminate right away
    Sys.sleep(0.5)
    return()
  }
  t_max <- Sys.time() + timeout
  while (isTRUE(parallelly::isNodeAlive(node))) {
    if (Sys.time() > t_max) stop("Worker did not terminate in time")
    Sys.sleep(0.05)
  }
}

## Launch a future, shut down its backend, and wait for its worker to
## terminate
old_future <- function(strategy) {
  plan(strategy, workers = 2L)
  f <- future({ Sys.sleep(1.0); 1L })
  node <- get_node(f)
  plan(sequential)
  ## Workers that are not interrupted terminate when they are done
  wait_until_terminated(node)
  f
}

query <- function(f) {
  stopifnot(resolved(f))
  v <- tryCatch(value(f), error = identity)
  stopifnot(inherits(v, "FutureCanceledError"))
}

## Open some files, call fcn(), and assert that the files are still intact
with_files <- function(fcn) {
  files <- replicate(4L, tempfile(fileext = ".txt"))
  cons <- lapply(files, FUN = file, open = "w")
  on.exit({
    for (con in cons) try(close(con), silent = TRUE)
    file.remove(files)
  })
  for (con in cons) cat("before\n", file = con)
  fcn()
  for (con in cons) {
    cat("after\n", file = con)
    flush(con)
  }
  for (file in files) {
    stopifnot(identical(readLines(file), c("before", "after")))
  }
}

## A sequential future is resolved already when created
strategies <- setdiff(supportedStrategies(), "sequential")

for (strategy in strategies) {
  message(sprintf("plan('%s') ...", strategy))

  message("- connections opened by the user are left alone")
  cons_before <- get_connections()
  f <- old_future(strategy)
  with_files(function() query(f))
  ## No workers were launched
  delta <- diff_connections(get_connections(), cons_before)
  print(delta)
  stopifnot(length(delta[["added"]]) == 0L)

  message("- futures and workers of the current backend are left alone")
  f <- old_future(strategy)
  plan(strategy, workers = 2L)
  fs <- lapply(1:2, FUN = function(ii) future({ Sys.sleep(1.0); ii }))
  query(f)
  stopifnot(identical(value(fs), list(1L, 2L)))
  stopifnot(nbrOfFreeWorkers() == 2L)

  message("- terminated workers are still relaunched, also after restoring a plan")
  oplan <- plan(sequential)
  plan(oplan)
  f <- future(tools::pskill(Sys.getpid()))
  ## Give the worker time to terminate; with 'multicore', a future whose
  ## worker is about to terminate might produce another type of FutureError
  Sys.sleep(1.0)
  v <- tryCatch(value(f), error = identity)
  stopifnot(inherits(v, "FutureInterruptError"))
  stopifnot(nbrOfFreeWorkers() == 2L)
  fs <- lapply(1:2, FUN = function(ii) future(ii))
  stopifnot(identical(value(fs), list(1L, 2L)))

  ## No out-of-sync warnings when shutting down
  withCallingHandlers({
    plan(sequential)
  }, FutureWarning = function(w) stop(conditionMessage(w)))

  if (strategy != "multicore") {
    message("- worker connections closed by someone else")
    plan(strategy, workers = 2L)
    f <- future({ Sys.sleep(0.5); 1L })
    node <- get_node(f)
    close(node[["con"]])
    ## In R (< 4.0.0), such workers do not terminate by themselves
    if (getRversion() < "4.0.0") parallelly::killNode(node)
    wait_until_terminated(node)
    with_files(function() {
      stopifnot(resolved(f))
      v <- tryCatch(value(f), error = identity)
      stopifnot(inherits(v, "FutureInterruptError"))
    })
    fs <- lapply(1:2, FUN = function(ii) future(ii))
    stopifnot(identical(value(fs), list(1L, 2L)))
    plan(sequential)
  }

  message(sprintf("plan('%s') ... done", strategy))
}

message("Shut down future backend")
plan(sequential)
gc()
