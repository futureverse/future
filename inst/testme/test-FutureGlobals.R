#' @tags FutureGlobals

library(future)

message("*** FutureGlobals() ...")

fg1 <- FutureGlobals()
print(fg1)
stopifnot(
  inherits(fg1, "FutureGlobals"),
  identical(attr(class(fg1), "package", exact = TRUE), "future")
)

fg2 <- FutureGlobals(fg1)
print(fg2)
stopifnot(identical(attr(class(fg2), "package", exact = TRUE), "future"))

g <- globals::as.Globals(list(a = 1, b = 1:3))
print(g)

fg3 <- FutureGlobals(g)
print(fg3)
stopifnot(identical(attr(class(fg3), "package", exact = TRUE), "future"))

fg4 <- as.FutureGlobals(g)
print(fg4)
stopifnot(identical(attr(class(fg4), "package", exact = TRUE), "future"))

print(resolved(fg3))

fg <- fg4

fg_unique <- unique(fg)
print(fg_unique)

fg_resolved <- resolve(fg)
print(fg_resolved)

message("- FutureGlobals() - subsetting and total size ...")
fg <- as.FutureGlobals(list(small = 1, large = rnorm(1e5)))
attr(fg, "total_size") <- 8e5

## Same set of elements
stopifnot(identical(attr(fg[], "total_size"), 8e5))
stopifnot(identical(attr(fg[1:2], "total_size"), 8e5))

## Not the same set of elements
stopifnot(is.na(attr(fg["small"], "total_size")))
stopifnot(is.na(attr(fg[-2], "total_size")))

## A small subset of too large globals can be used
oopts <- options(future.globals.maxSize = 1e5)
plan(cluster, workers = 1L)
f <- future(small, globals = fg["small"])
stopifnot(value(f) == 1)
res <- tryCatch(future(large, globals = fg["large"]), error = identity)
stopifnot(inherits(res, "FutureError"))
plan(sequential)
options(oopts)

message("- FutureGlobals() - exceptions ...")

res <- tryCatch(g <- FutureGlobals(NULL), error = identity)
print(res)
stopifnot(inherits(res, "error"))

message("*** FutureGlobals() ... DONE")

