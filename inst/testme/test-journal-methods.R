#' @tags journal sequential

library(future)

journal <- future:::journal

oopts <- options(future.journal = TRUE)
plan(sequential)

mkfuture <- function(x) {
  f <- future(x)
  value(f)
  f
}

f1 <- mkfuture(1L)
f2 <- mkfuture(2L)

message("*** journal() - Future ...")

j <- journal(f1)
print(class(j))
stopifnot(inherits(j, "FutureJournal"), is.data.frame(j), nrow(j) > 0L)
stopifnot(all(c("event", "start") %in% names(j)))

message("*** journal() - Future ... DONE")


message("*** journal() - FutureJournal ...")

## Without a baseline the journal is returned as-is
stopifnot(identical(journal(j), j))

## 'baseline = TRUE' uses the first observed timestamp
j2 <- journal(j, baseline = TRUE)
print(class(j2))
stopifnot(inherits(j2, "FutureJournal"), "at" %in% names(j2))
stopifnot(min(j2[["at"]], na.rm = TRUE) == 0)

## A numeric baseline is used as-is
j3 <- journal(j, baseline = 0)
stopifnot(inherits(j3, "FutureJournal"), "at" %in% names(j3))

message("*** journal() - FutureJournal ... DONE")


message("*** journal() - list ...")

## Journals of several futures are stacked
jl <- journal(list(f1, f2))
print(class(jl))
stopifnot(inherits(jl, "FutureJournal"), is.data.frame(jl))
stopifnot(nrow(jl) == nrow(journal(f1)) + nrow(journal(f2)))

## The relative times are measured from the earliest event of all futures
stopifnot("at" %in% names(jl))
stopifnot(min(jl[["at"]], na.rm = TRUE) == 0)

## An explicit baseline is passed through
jl2 <- journal(list(f1, f2), baseline = 0)
stopifnot(inherits(jl2, "FutureJournal"), nrow(jl2) == nrow(jl))

baseline <- Sys.time() - 3600
for (x in list(list(f1, f2), list(journal(f1), journal(f2)))) {
  jl3 <- journal(x, baseline = baseline)
  stopifnot(all.equal(
    as.numeric(jl3[["at"]], units = "secs"),
    as.numeric(difftime(jl3[["start"]], baseline, units = "secs"))
  ))
}

## An empty list gives an empty journal
jl0 <- journal(list())
print(jl0)
stopifnot(
  identical(class(jl0), class(jl)),
  nrow(jl0) == 0L,
  identical(names(jl0), names(jl))
)
res <- tryCatch(summary(jl0), error = identity)
stopifnot(inherits(res, "error"), grepl("empty", conditionMessage(res)))

message("*** journal() - list ... DONE")


message("*** journal() - canceled future ...")

f_can <- cancel(future(42L, lazy = TRUE))
res_can <- tryCatch(value(f_can), error = identity)
stopifnot(inherits(res_can, "FutureCanceledError"))
j_can <- journal(f_can)
stopifnot(inherits(j_can, "FutureJournal"), !is.element("evaluate", j_can[["event"]]))

message("*** journal() - canceled future ... DONE")


message("*** summary() - FutureJournal ...")

s <- summary(j)
print(class(s))
stopifnot(inherits(s, "FutureJournalSummary"), is.data.frame(s))

## 'workers' scales the summary
s2 <- summary(j, workers = 2)
stopifnot(inherits(s2, "FutureJournalSummary"))

## 'workers' must be a single, finite value >= 1
for (workers in list(c(1, 2), NA_real_, 0, "two")) {
  res <- tryCatch(summary(j, workers = workers), error = identity)
  print(res)
  stopifnot(inherits(res, "error"))
}

## The summary can be printed
print(s)

## Futures longer than 60s (difftime auto-selects 'mins') compute accurate
## walltime, evaluate_ratio, and overhead_ratio
t0 <- as.POSIXct("2026-01-01 00:00:00", tz = "UTC")
mk_long_journal <- function(uuid, offset = 0) {
  d <- data.frame(
    event = factor(c("create", "evaluate", "gather"),
                   levels = c("lifespan", "create", "launch", "resolved", "gather", "evaluate")),
    category = factor(c("overhead", "evaluation", "overhead"),
                      levels = c("evaluation", "overhead", "waiting", "other")),
    parent = factor(c(NA, NA, NA)),
    start = t0 + offset + c(0, 0.25, 119.75),
    at = as.difftime(offset + c(0, 0.25, 119.75), units = "secs"),
    duration = as.difftime(c(0.25, 119.5, 0.25), units = "secs"),
    future_label = NA_character_,
    future_uuid = factor(uuid),
    session_uuid = factor("sess-1"),
    stringsAsFactors = FALSE
  )
  class(d) <- c("FutureJournal", class(d))
  d
}
j_long1 <- mk_long_journal("f-1", offset = 0)
s_long1 <- summary(j_long1)
stopifnot(
  inherits(s_long1[["walltime"]], "difftime"),
  abs(as.numeric(s_long1[["walltime"]], units = "secs") - 120) < 1e-6,
  abs(s_long1[["evaluate_ratio"]] - 119.5 / 120) < 1e-6,
  abs(s_long1[["overhead_ratio"]] - 0.5 / 120) < 1e-6
)

j_long2 <- rbind(j_long1, mk_long_journal("f-2", offset = 120))
class(j_long2) <- c("FutureJournal", "data.frame")
s_long2 <- summary(j_long2)
stopifnot(
  inherits(s_long2[["walltime"]], "difftime"),
  all(abs(as.numeric(s_long2[["walltime"]], units = "secs") - c(120, 120, 120, 120, 240)) < 1e-6),
  all(abs(s_long2[["evaluate_ratio"]] - 119.5 / 120) < 1e-6),
  all(abs(s_long2[["overhead_ratio"]] - 0.5 / 120) < 1e-6)
)

## Events are matched by future, regardless of the order of the rows
j_short <- mk_long_journal("f-2", offset = 200)
j_short[["start"]][3] <- j_short[["start"]][1] + 9.75
j_short[["duration"]][2] <- 9.5
j_two <- rbind(j_long1, j_short)
class(j_two) <- class(j_long1)
s_two <- summary(j_two)
stopifnot(
  all(abs(as.numeric(s_two[["walltime"]], units = "secs") - c(10, 65, 65, 120, 130)) < 1e-6)
)
is_gather <- (j_two[["event"]] == "gather")
s_two2 <- summary(j_two[c(which(!is_gather), rev(which(is_gather))), ])
stopifnot(all.equal(s_two2, s_two))

## Futures that were never evaluated, e.g. canceled ones
## (a) 'j_can' has a 'gather' event, because value() was called
s_can <- summary(j_can)
print(s_can)
stopifnot(
  inherits(s_can, "FutureJournalSummary"),
  is.na(s_can[["evaluate"]]),
  !is.na(s_can[["walltime"]])
)

## (b) Never collected
j_can <- journal(cancel(future(42L, lazy = TRUE)))
stopifnot(!is.element("gather", j_can[["event"]]))
s_can <- summary(j_can)
print(s_can)
stopifnot(
  inherits(s_can, "FutureJournalSummary"),
  attr(s_can, "nbr_of_futures") == 1L,
  is.na(s_can[["evaluate"]]),
  is.na(s_can[["walltime"]])
)

j_mix <- rbind(j_long1, j_short, j_can)
class(j_mix) <- class(j_long1)
s_mix <- summary(j_mix)
print(s_mix)
stopifnot(
  attr(s_mix, "nbr_of_futures") == 3L,
  all.equal(s_mix[["evaluate"]], s_two[["evaluate"]]),
  all.equal(s_mix[["walltime"]], s_two[["walltime"]])
)

message("*** summary() - FutureJournal ... DONE")

options(oopts)
plan(sequential)
