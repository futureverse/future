#' Gets the logged journal of events for a future
#'
#' _WARNING: This function is under development. It can change at any time.
#' For now, please, do not depend on this function in a published R package._
#'
#' @param x A [Future] object.
#'
## @param baseline (POSIXct; optional) A timestamp to server as time zero
## for the relative start time (`at`). If `TRUE` (default), then the
## earliest timepoint observed is used as the baseline.
#'
#' @param \ldots Not used.
#'
#' @return
#' A data frame of class `FutureJournal` with columns:
#'
#'  1.        `event` (factor)           - type of event that took place
#'  2.     `category` (factor)           - the category of the event
#'  3.       `parent` (character string) - (to be describe)
#'  4.        `start` (POSIXct)          - the timestamp when the event started
#'  5.           `at` (difftime)         - the time when the event started
#'                                         relative to first event
#'  6.     `duration` (difftime)         - the duration of the event
#'  7. `future_label` (character string) - the label of the future 
#'  8.  `future_uuid` (factor)           - the UUID of the future
#'  9. `session_uuid` (factor)           - the UUID of the R session where the
#'                                         event took place
#'
#' The common events are:
#'
#'  *   `create` - the future was created (an `overhead`)
#'  *   `launch` - the future was launched (an `overhead`)
#'  * `evaluate` - the future was evaluated (an `evaluation`)
#'  * `resolved` - the future was queried (may be occur multiple times)
#'                 (an `overhead`)
#'  *   `gather` - the results was retrieved (an `overhead`)
#'
#' but others may be added by other Future classes.
#'
#' Common event categories are:
#'
#'  * `evaluation` - processing time is spent on evaluation
#'  *   `overhead` - processing time is spent on orchestrating the future
#'  *    `waiting` - processing time is spent on waiting to set up or
#'                   querying the future
#'
#' but others may be added by other Future classes.
#'
#' The data frame is sorted by the `at` time.
#' Note that the timestamps for the `evaluate` event are based on the local
#' time on the worker. The system clocks on the worker and the calling R
#' system may not be in perfect sync.
#'
#' @section Enabling and disabling event logging:
#' To enable logging of events, set option `future.journal` is TRUE.
#' To disable, set it to FALSE (default).
#'
#' @example incl/journal.R
#'
#' @seealso
#' Use `future.tools::capture_journals()` to capture journals from all futures.
#'
#' @keywords internal
#' @noRd
journal <- function(x, ...) UseMethod("journal")

#' @export
journal.Future <- function(x, ...) {
  data <- x[[".journal"]]
  if (is.null(data)) {
    label <- sQuoteLabel(x[["label"]])
    stopf("No journal is available for future (%s). Did you forget to enable journaling?", label)
  }
  stop_if_not(inherits(data, "FutureJournal"))
  session_uuid <- x[["owner"]]
  stop_if_not(length(session_uuid) == 1L, is.character(session_uuid), !is.na(session_uuid))
  
  session_uuid <- rep(session_uuid, times = nrow(data))
  
  ## Backward compatibility (until all backends does this)
  if (!is.element("evaluate", data[["event"]]) && inherits(x[["result"]], "FutureResult")) {
    stop_if_not(is.character(session_uuid))
    x <- appendToFutureJournal(x,
         event = "evaluate",
      category = "evaluation",
         start = x[["result"]][["started"]],
          stop = x[["result"]][["finished"]]
    )
    data <- x[[".journal"]]
    stop_if_not(length(x[["result"]][["session_uuid"]]) == 1L, is.character(x[["result"]][["session_uuid"]]))
    session_uuid <- c(session_uuid, x[["result"]][["session_uuid"]])
    stop_if_not(inherits(data, "FutureJournal"))
  }

  ## Find relative time zero
  baseline <- min(data[["start"]], na.rm = TRUE)

  ## Append 'at' and 'duration'
  data[["at"]] <- data[["start"]] - baseline
  data[["duration"]] <- data[["stop"]] - data[["start"]]
  data[["stop"]] <- NULL

  ## Append future 'label'
  data[["future_label"]] <- if (is.null(x[["label"]])) NA_character_ else x[["label"]]

  ## Append future UUID
  data[["future_uuid"]] <- as.factor(paste(x[["uuid"]], collapse = "-"))

  ## Append session UUID
  data[["session_uuid"]] <- as.factor(session_uuid)

  ## Coerce 'event' to a factor
  known_levels <- c("lifespan", "create", "launch", "resolved", "gather", "evaluate")
  extra_levels <- c("attachPackages", "eraseWorker", "exportGlobals", "receiveResult", "getWorker")
  other_levels <- sort(setdiff(data[["event"]], known_levels))
  levels <- c(known_levels, other_levels)
  data[["event"]] <- factor(data[["event"]], levels = levels)

  ## Coerce 'category' to a factor
  levels <- c("evaluation", "overhead", "waiting")
  data[["category"]] <- factor(data[["category"]], levels = levels)

  ## Coerce 'category' to a factor
  levels <- c("evaluation", "overhead", "waiting")
  data[["category"]] <- factor(data[["category"]], levels = levels)

  ## Sort by relative start time
  if (nrow(data) > 1L) data <- data[order(data[["at"]]), ]

  data
}

#' @export
journal.FutureJournal <- function(x, baseline = NULL, ...) {
  ## Reset relative time zero?
  if (!is.null(baseline)) {
    if (isTRUE(baseline)) baseline <- min(x[["start"]], na.rm = TRUE)
    x[["at"]] <- x[["start"]] - baseline
  }
  x
}

#' @export
journal.list <- function(x, baseline = TRUE, ...) {
  ## Nothing to do?
  if (length(x) == 0L) return(emptyFutureJournal())

  ## Get the journals first, because journal() for Future objects does
  ## not support argument 'baseline'
  x <- lapply(x, FUN = journal, ...)

  ## Reset relative time zero to the first observed timestamp?
  if (isTRUE(baseline)) {
    start <- lapply(x, FUN = function(x) min(x[["start"]], na.rm = TRUE))
    start <- do.call(c, start)
    baseline <- min(start, na.rm = TRUE)
  }
  
  js <- lapply(x, FUN = journal, baseline = baseline, ...)

  class <- class(js[[1]])
  js <- do.call(rbind, js)
  class(js) <- class
  
  js
}


## A journal without events, with the same columns as journal() returns
emptyFutureJournal <- function() {
  no_time <- as.difftime(numeric(0L), units = "secs")
  data <- data.frame(
           event = factor(levels = c("lifespan", "create", "launch", "resolved", "gather", "evaluate")),
        category = factor(levels = c("evaluation", "overhead", "waiting")),
          parent = character(0L),
           start = as.POSIXct(numeric(0L), origin = "1970-01-01"),
              at = no_time,
        duration = no_time,
    future_label = character(0L),
     future_uuid = factor(),
    session_uuid = factor(),
    stringsAsFactors = FALSE
  )
  prepend_class(data, "FutureJournal")
}


#' @export
print.FutureJournal <- function(x, digits.secs = 3L, ...) {
  oopts <- options(digits.secs = digits.secs)
  on.exit(options(oopts))
  NextMethod("print")
}


#' @export
summary.FutureJournal <- function(object, workers = NULL, ...) {
  ## To please 'R CMD check'
  event <- future_uuid <- median <- parent <- category <- NULL

  if (!is.null(workers)) {
    stop_if_not(
      length(workers) == 1L,
      is.numeric(workers),
      !is.na(workers),
      workers >= 1
    )
  }

  dt_top <- subset(object, is.na(parent))

  uuids <- unique(dt_top[["future_uuid"]])
  nbr_of_futures <- length(uuids)
  if (nbr_of_futures == 0L) stop("Cannot summarize an empty future journal")

  ## Summarize over futures, while ignoring those with missing values, e.g.
  ## futures that were canceled, or not yet collected
  aggregate_times <- function(t, fcn_name) {
    t <- t[!is.na(t)]
    if (length(t) == 0L) return(as.difftime(NA_real_, units = "secs"))
    fcn <- get(fcn_name, mode = "function")
    fcn(t)
  }

  ## Normalize 'duration' to seconds
  if (inherits(dt_top[["duration"]], "difftime")) {
    units(dt_top[["duration"]]) <- "secs"
  }

  ## Calculate 'stop' times
  dt_top[["stop"]] <- dt_top[["start"]] + dt_top[["duration"]]

  ## -------------------------------------------------------
  ## 1. Calculate the total walltime
  ## -------------------------------------------------------
  ## Durations from when 'create' starts until 'gather' finishes (per
  ## future, in seconds). It is NA for futures that lack any of the two
  t_delta <- vapply(uuids, FUN = function(uuid) {
    dt_uuid <- subset(dt_top, future_uuid == uuid)
    t_begin <- subset(dt_uuid, event == "create")[["start"]]
    t_end <- subset(dt_uuid, event == "gather")[["stop"]]
    if (length(t_begin) == 0L || length(t_end) == 0L) return(NA_real_)
    as.numeric(difftime(t_end[length(t_end)], t_begin[1], units = "secs"))
  }, FUN.VALUE = NA_real_)
  t_delta <- as.difftime(t_delta, units = "secs")

  ## Build table
  if (length(uuids) > 1L) {
    t <- c(
         min = as.numeric(aggregate_times(t_delta, "min"), units = "secs"),
        mean = as.numeric(aggregate_times(t_delta, "mean"), units = "secs"),
      median = as.numeric(aggregate_times(t_delta, "median"), units = "secs"),
         max = as.numeric(aggregate_times(t_delta, "max"), units = "secs"),
       total = as.numeric(aggregate_times(t_delta, "sum"), units = "secs")
    )
    row_names <- c("min", "mean", "median", "max", "total")
  } else {
    t <- c(total = as.numeric(aggregate_times(t_delta, "sum"), units = "secs"))
    row_names <- "total"
  }
  t <- as.difftime(t, units = "secs")
  stats <- data.frame(walltime = t, row.names = row_names)
  

  ## -------------------------------------------------------
  ## 2. Calculate efficiency
  ## -------------------------------------------------------
  ## (a) Per future
  eff <- list()
  for (kk in seq_along(uuids)) {
    uuid <- uuids[[kk]]
    dt_uuid <- subset(dt_top, future_uuid == uuid)
    res <- data.frame(
      evaluate = aggregate_times(subset(dt_uuid, category == "evaluation")[["duration"]], "sum"),
      overhead = aggregate_times(subset(dt_uuid, category == "overhead")[["duration"]], "sum")
    )
    res[["duration"]] <- t_delta[kk]
    eff[[uuid]] <- res
  }
  eff <- do.call(rbind, eff)

  ## (b) Summary
  res <- NULL
  if (length(uuids) > 1L) {
    t <- lapply(c("min", "mean", "median", "max"), FUN = function(fcn_name) {
      t <- as.data.frame(lapply(eff, FUN = aggregate_times, fcn_name))
      rownames(t) <- fcn_name
      t
    })
    t <- do.call(rbind, t)
    res <- t
  }

  ## (c) Total
  t <- as.data.frame(lapply(eff, FUN = aggregate_times, "sum"))
  rownames(t) <- "total"
  res <- rbind(res, t)

  ## (d) Combine
  stats <- cbind(stats, res)

  ## (e) Fractions
  stats[["evaluate_ratio"]] <- as.numeric(stats[["evaluate"]], units = "secs") / as.numeric(stats[["duration"]], units = "secs")
  stats[["overhead_ratio"]] <- as.numeric(stats[["overhead"]], units = "secs") / as.numeric(stats[["duration"]], units = "secs")

  stats[["summary"]] <- rownames(stats)
  rownames(stats) <- NULL
  stats <- stats[, c("summary", "evaluate", "evaluate_ratio", "overhead", "overhead_ratio", "duration", "walltime")]


  ## -------------------------------------------------------
  ## 3. Group-level (parallel) metrics
  ## -------------------------------------------------------
  ## True wall-clock time for the whole group. This is different from
  ## walltime[total], which is the cumulative sum across futures)
  wall_secs <- as.numeric(
    max(dt_top[["stop"]], na.rm = TRUE) - min(dt_top[["start"]], na.rm = TRUE),
    units = "secs"
  )
  wallclock <- as.difftime(wall_secs, units = "secs")

  cumulative_evaluate <- sum(eff[["evaluate"]], na.rm = TRUE)
  cumulative_overhead <- sum(eff[["overhead"]], na.rm = TRUE)
  cumulative_evaluate_secs <- as.numeric(cumulative_evaluate, units = "secs")

  speedup <- if (wall_secs > 0) cumulative_evaluate_secs / wall_secs else NA_real_
  critical_path <- aggregate_times(t_delta, "max")

  ## Auto-detect peak parallelism: the maximum number of 'evaluate'
  ## events that overlap in wall-clock time. This is backend-agnostic
  ## and works for ephemeral backends (e.g. 'multicore', where every
  ## future runs in a unique short-lived process and counting distinct
  ## session UUIDs would equal the number of futures rather than the
  ## pool size).
  ev_rows <- which(object[["event"]] == "evaluate")
  if (length(ev_rows) > 0L) {
    starts_num <- as.numeric(object[["start"]][ev_rows])
    stops_num <- starts_num +
      as.numeric(object[["duration"]][ev_rows], units = "secs")
    edges <- data.frame(
      t = c(starts_num, stops_num),
      d = c(rep(1L, length(starts_num)), rep(-1L, length(stops_num)))
    )
    ## Process +1 before -1 at identical times so concurrent zero-gap
    ## intervals aren't undercounted.
    edges <- edges[order(edges[["t"]], -edges[["d"]]), ]
    workers_used <- max(cumsum(edges[["d"]]))
  } else {
    workers_used <- 1L
  }
  
  ## Denominator for parallel efficiency: caller's 'workers' (e.g. pool
  ## size from nbrOfWorkers()) if given, otherwise auto-detected count.
  if (is.null(workers)) workers <- workers_used
  parallel_eff <- if (!is.na(speedup)) speedup / workers else NA_real_

  attr(stats, "nbr_of_futures") <- length(uuids)
  attr(stats, "workers_used") <- workers_used
  attr(stats, "workers") <- workers
  attr(stats, "wallclock") <- wallclock
  attr(stats, "cumulative_evaluation") <- cumulative_evaluate
  attr(stats, "cumulative_overhead") <- cumulative_overhead
  attr(stats, "speedup") <- speedup
  attr(stats, "parallel_efficiency") <- parallel_eff
  attr(stats, "critical_path") <- critical_path
  stats <- prepend_class(stats, "FutureJournalSummary")
  stats
}


#' @export
summary.FutureJournalList <- function(object, ...) {
  x <- do.call(rbind, object)
  summary(x, ...)
}

#' @export
print.FutureJournalList <- function(x, workers = NULL, ...) {
  print(summary(x, workers = workers), ...)
}


#' @export
print.FutureJournalSummary <- function(x, ...) {
  cat(sprintf("Number of futures:     %d\n", attr(x, "nbr_of_futures")))
  workers <- attr(x, "workers")
  workers_used <- attr(x, "workers_used")
  if (!is.null(workers_used)) {
    if (!is.null(workers) && workers != workers_used) {
      cat(sprintf("Workers used (peak):   %d (of %d available) [concurrent]\n",
                  workers_used, workers))
    } else {
      cat(sprintf("Workers used (peak):   %d [concurrent]\n", workers_used))
    }
  }
  wc <- attr(x, "wallclock")
  if (!is.null(wc)) {
    cat(sprintf("Wall-clock:            %s\n", format(wc)))
  }
  ce <- attr(x, "cumulative_evaluation")
  if (!is.null(ce)) {
    cat(sprintf("Cumulative evaluation: %s (serial estimate)\n", format(ce)))
  }
  co <- attr(x, "cumulative_overhead")
  if (!is.null(co)) {
    cat(sprintf("Cumulative overhead:   %s\n", format(co)))
  }
  sp <- attr(x, "speedup")
  if (!is.null(sp) && !is.na(sp)) {
    cat(sprintf("Speedup:               %.2fx\n", sp))
  }
  pe <- attr(x, "parallel_efficiency")
  if (!is.null(pe) && !is.na(pe)) {
    cat(sprintf("Parallel efficiency:   %.1f%% (of %d %s)\n",
                100 * pe, workers,
                if (workers == 1L) "worker" else "workers"))
  }
  cp <- attr(x, "critical_path")
  if (!is.null(cp)) {
    cat(sprintf("Critical path:         %s (longest single future)\n", format(cp)))
  }
  cat("\nPer-future statistics:\n")
  NextMethod("print")
}


makeFutureJournal <- function(x, event = "create", category = "other", parent = NA_character_, start = stop, stop = Sys.time()) {
  stop_if_not(
    inherits(x, "Future"),
    is.null(x[[".journal"]]),
    length(event) == 1L, is.character(event), !is.na(event),
    length(category) == 1L, is.character(category), !is.na(category),
    length(parent) == 1L, is.character(parent),
    length(start) == 1L, inherits(start, "POSIXct"),
    length(stop) == 1L, inherits(stop, "POSIXct")
  )

  data <- data.frame(event = event, category = category, parent = parent, start = start, stop = stop)
  data <- prepend_class(data, "FutureJournal")
  x[[".journal"]] <- data
  x
}

updateFutureJournal <- function(x, event, start = NULL, stop = Sys.time()) {
  ## Nothing to do?
  if (!inherits(x[[".journal"]], "FutureJournal")) return(x)

  stop_if_not(
    inherits(x, "Future"),
    length(event) == 1L, is.character(event), !is.na(event),
    is.null(start) || (length(start) == 1L && inherits(start, "POSIXct")),
    is.null(stop) || (length(stop) == 1L && inherits(stop, "POSIXct"))
  )

  data <- x[[".journal"]]
  stop_if_not(inherits(data, "FutureJournal"))
  row <- which(data[["event"]] == event)
  n <- length(row)
  if (n == 0L) stop("No such 'event' entry in journal: ", sQuote(event))
  if (n > 1L) row <- row[n]
  entry <- data[row, ]
  if (!is.null(start)) entry[["start"]] <- start
  if (!is.null(stop)) entry[["stop"]] <- stop
  data[row, ] <- entry
  stop_if_not(inherits(data, "FutureJournal"))
  x[[".journal"]] <- data
  x
}


appendToFutureJournal <- function(x, event, category = "other", parent = NA_character_, start = Sys.time(), stop = as.POSIXct(NA_real_), skip = TRUE) {
  ## Nothing to do?
  if (!inherits(x[[".journal"]], "FutureJournal")) return(x)

  if (skip && is.element(event, x[[".journal"]][["event"]])) return(x)
  
  stop_if_not(
    inherits(x, "Future"),
    length(event) == 1L, is.character(event), !is.na(event),
    length(category) == 1L, is.character(category), !is.na(category),
    length(parent) == 1L, is.character(parent),
    length(start) == 1L, inherits(start, "POSIXct"),
    length(stop) == 1L, inherits(stop, "POSIXct")
  )

  data <- data.frame(event = event, category = category, parent = parent, start = start, stop = stop)
  x[[".journal"]] <- rbind(x[[".journal"]], data)
  x
}



#' @rdname FutureCondition
#' @export
FutureJournalCondition <- function(message, journal, call = NULL, uuid = future[["uuid"]], future = NULL) {
  stop_if_not(inherits(journal, "FutureJournal"))
  cond <- FutureCondition(message = message, call = call, uuid = uuid, future = future)
  cond[["journal"]] <- journal
  cond <- prepend_class(cond, "FutureJournalCondition")
  cond
}

#' @export
journal.FutureJournalCondition <- function(x, ...) {
  x[["journal"]]
}
