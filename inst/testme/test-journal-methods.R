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

message("*** summary() - FutureJournal ... DONE")

options(oopts)
plan(sequential)
