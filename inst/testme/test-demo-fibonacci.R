#' @tags demo fibonacci
#' @tags sequential

library(future)
plan(sequential)
options(future.debug = FALSE)

message("*** Fibonacci demo of the 'future' package ...")
# Temporarily protect against non-default R_FUTURE_PLAN
oopts <- options(future.plan = NULL)
if (requireNamespace("listenv", quietly = TRUE)) {
  demo("fibonacci", package = "future", ask = FALSE)
} else {
  res <- tryCatch(demo("fibonacci", package = "future", ask = FALSE), error = identity)
  stopifnot(inherits(res, "error"), grepl("listenv", conditionMessage(res), fixed = TRUE))
}
options(oopts)
message("*** Fibonacci demo of the 'future' package ... DONE")
