#' Registry of Active Futures
#'
#' @param where (character string) The name of the registry, which is
#' decided by the [FutureBackend].
#'
#' @param action (character string)
#'  If `"add"`, add `future` to registry.
#'  If `"remove"`, remove `future` to registry.
#'  If `"contains"`, checks whether `future` is in registry.
#'
#'  If `"list"`, return a list of active [Future]:s.
#'
#'  If `"collect-first"`, find an active [Future] that is resolved
#'  and collects its [FutureResult].
#'  If `"collect-all"`, find all active [Future] that are resolved
#'  and collects their [FutureResult]:s.
#'  Collecting the result of a future frees up the corresponding worker
#'  process, but the worker will not be available to take on new tasks
#'  until the future has been removed from the registry.
#'
#'  If `"reset"`, drops a registered [Future]:s without any attempts
#'  to collect their values etc.
#'
#' @param future ([Future] object; optional) Required when `action` is
#' `"add"`, `"remove"`, or `"contains"`. Ignored otherwise.
#'
#' @param mustWork (logical) If TRUE (default), an error is produced if
#' the action cannot be performed. If FALSE, the action is skipped
#' silently instead.
#' Currently, only `action = "remove"` supports `mustWork = FALSE`,
#' where it skips the removal if `future` is not registered. This is
#' useful in cleanup code that might be reached more than once for the
#' same future. Ignored for other actions.
#'
#' @param earlySignal (logical) If TRUE (default), the results of all
#' resolved futures are collected for futures that are set up for early
#' signalling (deprecated).
#' This does not apply when `action = "collect-all"`.
#'
#' @param \ldots Not used.
#'
#' @param debug (logical) If TRUE, debug messages are outputted.
#'
#' @return
#' A list of active [Future]:s.
#'
#' @noRd
FutureRegistry <- local({
  db <- list()

  indexOf <- function(futures, future) {
    for (ii in seq_along(futures)) {
      if (identical(future, futures[[ii]])) return(ii)
    }
    NA_integer_
  }

  collectValues <- function(where, futures, firstOnly = TRUE, debug = FALSE) {
    if (debug) {
      mdebugf_push("collectValues('%s', firstOnly = %s) ...", where, firstOnly)
      on.exit(mdebugf_pop())
    }

    for (ii in seq_along(futures)) {
      future <- futures[[ii]]

      ## Is future even launched?
      if (future[["state"]] == "created") {
        if (debug) mdebugf("Skipping non-launched future at position #%d", ii)
        next
      }

      ## NOTE: It is when calling resolved() on a future with
      ##       early signaling is enabled that conditioned
      ##       may be signaled.
      if ((!future[["state"]] %in% "created") &&
          resolved(future, .signalEarly = FALSE)) {
        if (debug) mdebugf_push("Future at position #%d is resolved ...", ii)
        ## (a) Let future cleanup after itself, iff needed.
        ##     This, this may result in a call to
        ##     FutureRegistry(..., action = "remove").
        tryCatch({
          value(future, stdout = FALSE, signal = FALSE)
        }, FutureLaunchError = function(ex) {
          if (debug) mdebugf_pop()
          stop(ex)
        }, FutureInterruptError = function(ex) {
          ## Don't reset the future here, because then a canceled or an
          ## interrupted future would become a lazy future that is
          ## re-evaluated when the user calls value() on it
          if (future[["state"]] %in% c("submitted", "running")) {
            future[["state"]] <- "interrupted"
          }
          msg <- sprintf("[FUTURE INTERRUPTED]: Caught %s with error message: %s", class(ex)[1], conditionMessage(ex))
          warning(msg, call. = TRUE, immediate. = TRUE)
        }, FutureError = function(ex) {
          ## At a minimum, reset the future
          if (future[["state"]] %in% c("submitted", "running")) {
            future[["state"]] <- "failed"
          }
          future <- reset(future)
          ## It is not always possible to detect when a future fails to
          ## launch, e.g. there might be a broken Rprofile file that
          ## produces an error. Here we take a liberal approach an assume
          ## we can just drop the future with a warning.
          msg <- sprintf("[FUTURE BACKEND FAILURE]: Caught %s with error message: %s", class(ex)[1], conditionMessage(ex))
          warning(msg, call. = TRUE, immediate. = TRUE)
        })

        ## (b) Make sure future is removed from registry, unless
        ##     already done via above value() call.
        FutureRegistry(where, action = "remove", future = future, mustWork = FALSE, earlySignal = FALSE, debug = debug)

        ## (c) Collect only the first resolved future?
        if (firstOnly) {
          if (debug) mdebugf_pop()
          break
        }
        if (debug) mdebugf_pop()
      } else {
        if (debug) mdebugf("Future at position #%d is not resolved", ii)
      }
    } ## for (ii ...)
    
    futures
  } ## collectValues()


  function(where, action = c("add", "remove", "list", "contains", "collect-first", "collect-all", "reset"), future = NULL, mustWork = TRUE, earlySignal = TRUE, ..., debug = FALSE) {
    stop_if_not(length(where) == 1, nzchar(where))

    if (debug) {
      mdebugf_push("FutureRegistry('%s', action = '%s', earlySignal = %d) ...", where, action, earlySignal)
      on.exit(mdebugf_pop())
    }

    futures <- db[[where]]

    ## Automatically create?
    if (is.null(futures)) {
      futures <- list()
      db[[where]] <<- futures
      if (debug) mdebugf("Created empty registry %s", sQuote(where))
    }

    if (action == "add") {
      idx <- indexOf(futures, future = future)
      if (!is.na(idx)) {
        msg <- sprintf("INTERNAL ERROR: Cannot add to %s registry. %s is already registered.", sQuote(where), class(future)[1])
        if (debug) mdebug(msg)
        stop(FutureError(msg, future = future))
      }
      futures[[length(futures)+1L]] <- future
      db[[where]] <<- futures
      if (debug) mdebugf("Appended future to position #%d", length(futures))

      ## Update counters
      backend <- future[["backend"]]
      if (!is.null(backend)) {
        counters <- backend[["counters"]]
        counters["launched"] <- counters["launched"] + 1L
        backend[["counters"]] <- counters
      }
    } else if (action == "contains") {
      idx <- indexOf(futures, future = future)
      if (debug) {
        if (is.na(idx)) {
          mdebug("Future does not exist")
        } else {
          mdebugf("Future exists at position #%d", idx)
        }
      }
      return(!is.na(idx))
    } else if (action == "remove") {
      idx <- indexOf(futures, future = future)
      if (is.na(idx)) {
        ## Nothing to remove?
        if (!mustWork) {
          if (debug) mdebug("Future not registered; skipping removal")
          return(futures)
        }
        msg <- sprintf("INTERNAL ERROR: Cannot remove from %s registry. %s not registered.", sQuote(where), class(future)[1])
        if (debug) mdebug(msg)
        stop(FutureError(msg, future = future))
      }
      futures[[idx]] <- NULL
      db[[where]] <<- futures
      if (debug) mdebugf("Removed future from position #%d", idx)
      ## Update counters
      backend <- future[["backend"]]
      if (!is.null(backend)) {
        counters <- backend[["counters"]]
        counters["finished"] <- counters["finished"] + 1L
        backend[["counters"]] <- counters

        ## Update total runtime 
        result <- future[["result"]]
        if (inherits(result, "FutureResult")) {
          ## Skip if a time stamp is missing, because otherwise the total
          ## runtime would be lost for good
          times <- result[c("finished", "started")]
          if (all(lengths(times) == 1L) && !anyNA(times, recursive = TRUE)) {
            dt <- times[["finished"]] - times[["started"]]
            runtime <- backend[["runtime"]]
            runtime <- runtime + dt
            backend[["runtime"]] <- runtime
          }
        }
      }
    } else if (action == "collect-first") {
      collectValues(where, futures = futures, firstOnly = TRUE, debug = debug)
      futures <- db[[where]]
    } else if (action == "collect-all") {
      collectValues(where, futures = futures, firstOnly = FALSE, debug = debug)
      futures <- db[[where]]
      earlySignal <- FALSE ## Avoid second round of result collection
    } else if (action == "reset") {
      futures <- list()
      db[[where]] <<- futures
      if (debug) mdebug("Erased registry")
    } else if (action == "list") {
      if (debug) mdebug("Listing all futures")
    } else {
      msg <- sprintf("INTERNAL ERROR: Unknown action to %s registry: %s", sQuote(where), action)
      if (debug) mdebug(msg)
      stop(FutureError(msg, future = future))
    }

    ## Early signaling of conditions?
    if (earlySignal && length(futures) > 0L) {
      if (debug) mdebugf("Early signaling of %d future candidates ...", length(futures))
      ## Which futures have early signaling enabled?
      idxs <- lapply(futures, FUN = function(f) isTRUE(f[["earlySignal"]]))
      idxs <- which(unlist(idxs, use.names = FALSE))

      if (debug) mdebugf("Number of futures with early signaling requested: %d", length(idxs))

      ## Any futures to be scanned for early signaling?
      if (length(idxs) > 0) {
        ## Collect values, which will trigger signaling during
        ## calls to resolved().
        collectValues(where, futures = futures[idxs], firstOnly = FALSE)
        futures <- db[[where]]
      }
      if (debug) mdebugf("Early signaling of %d future candidates ... done", length(futures))
    }

    if (debug) mdebugf("Number of registered futures: %d", length(futures))
    futures
  }
})
