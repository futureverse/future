#' Reset a finished, failed, canceled, or interrupted future to a lazy future
#'
#' A future that has successfully completed, was [canceled][cancel] or interrupted,
#' or has failed due to an error, can be relaunched after resetting it.
#'
#' @param x A Future.
#'
#' @param \ldots Not used.
#'
#' @return
#' `reset()` returns a lazy, vanilla [Future] that can be relaunched.
#' Resetting a running future results in a [FutureError].
#' Resetting a future that was dropped using `value(..., drop = TRUE)`
#' results in a [FutureDroppedError], because it can no longer be relaunched.
#'
#' @details
#' If a [canceled][cancel] future is still being processed by its parallel
#' worker, then `reset()` waits until the worker is done, discards the
#' result, and releases the worker.
#'
#' A lazy, vanilla [Future] can be reused in another R session. For
#' instance, if we do:
#'
#' ```
#' library(future)
#' a <- 2
#' f <- future(42 * a, lazy = TRUE)
#' saveRDS(f, "myfuture.rds")
#' ```
#'
#' Then we can read and evaluate the future in another R session using:
#'
#' ```
#' library(future)
#' f <- readRDS("myfuture.rds")
#' v <- value(f)
#' print(v)
#' #> [1] 84
#' ```
#'
#' @example incl/reset.R
#'
#' @export
reset <- function(x, ...) {
  UseMethod("reset")
}


#' @export
reset.default <- function(x, ...) {
  x
}

#' @export
reset.list <- function(x, ...) {
  lapply(x, FUN = reset, ...)
}


#' @export
reset.environment <- function(x, ...) {
  fs <- futures(x)
  names <- names(fs)
  fs <- as.list(fs, all.names = TRUE)
  names(fs) <- names
  reset(fs, ...)
}


#' @export
reset.Future <- function(x, ...) {
  future <- x

  ## A dropped future has no expression, so it cannot be relaunched
  if (inherits(future, "DroppedFuture")) {
    msg <- sprintf("Cannot reset future (%s), because its content has been minimized using value(..., drop = TRUE)", sQuoteLabel(future))
    stop(FutureDroppedError(msg, future = future))
  }

  if (future[["state"]] %in% c("submitted", "running")) {
    msg <- sprintf("Cannot reset a %s future", future[["state"]])
    backend <- future[["backend"]]
    if (!inherits(backend, "FutureBackend")) {
      warning(FutureWarning(msg, future = future))
      return(future)
    }
    stop(FutureError(msg, future = future))
  }

  ## A canceled future might still occupy its worker
  waitForWorkerOfFuture(future)

  core_fields <- c(
    "version",
    "expr",
    "stdout",
    "conditions",
    "globals",
    "packages",
    "seed",
    "lazy",
    "local",
    "reset",
    "label",
    "earlySignal",
    "gc",
    "onReference",
    "calls",
    "state"
  )
  
  class(future) <- structure("Future", package = .packageName)

  drop <- setdiff(names(future), core_fields)
  for (name in drop) {
    future[[name]] <- NULL
  }

  future[["owner"]] <- session_uuid()
  counter <- .package[["futureCounter"]] <- .package[["futureCounter"]] + 1L
  future[["uuid"]] <- future_uuid(owner = future[["owner"]], counter = counter)

  future[["state"]] <- "created"
  future[["lazy"]] <- TRUE
  future[["actions"]] <- character(0L)
  
  future
} ## reset() for Future


## Waits for the parallel worker to be done with a future that is no longer of
## interest, e.g. because it was canceled, discards the result, and releases
## the worker. It returns immediately if the future does not occupy a worker.
waitForWorkerOfFuture <- function(future) {
  if (future[["state"]] == "created") return(invisible(future))

  backend <- future[["backend"]]
  if (!inherits(backend, "FutureBackend")) return(invisible(future))

  ## Not all backends have a registry, e.g. sequential
  reg <- backend[["reg"]]
  if (is.null(reg)) return(invisible(future))

  if (!FutureRegistry(reg, action = "contains", future = future, earlySignal = FALSE)) {
    return(invisible(future))
  }

  debug <- isTRUE(getOption("future.debug"))
  if (debug) {
    mdebugf_push("Waiting for the worker of %s %s (%s) ...", future[["state"]], class(future)[1], sQuoteLabel(future))
    on.exit(mdebugf_pop())
  }

  ## This blocks until the worker is done, or found to be terminated. The
  ## error is expected, e.g. FutureCanceledError.
  tryCatch(result(future), FutureError = identity)

  ## Make sure future is removed from the registry, unless already done above
  FutureRegistry(reg, action = "remove", future = future, mustWork = FALSE, earlySignal = FALSE)

  invisible(future)
}
