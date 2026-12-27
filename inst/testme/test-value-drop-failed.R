#' @tags value drop reset
#' @tags detritus-files
#' @tags sequential multisession multicore

## value(<list>, drop = TRUE) that signals an error must not drop the futures
## that failed. If it does, they cannot be reset and relaunched.

library(future)
options(future.debug = FALSE)

is_dropped <- function(fs) {
  vapply(fs, FUN = inherits, "DroppedFuture", FUN.VALUE = FALSE)
}

message("*** value(<list>, drop = TRUE) - failed futures ...")

for (strategy in supportedStrategies()) {
  message(sprintf("- plan('%s') ...", strategy))
  if (strategy == "sequential") plan(sequential) else plan(strategy, workers = 2L)

  for (inorder in c(TRUE, FALSE)) {
    message(sprintf("  - inorder = %s", inorder))

    ## Futures #2 and #3 fail the first time
    file <- tempfile()
    fs <- lapply(1:3, FUN = function(ii) future({
      if (ii > 1 && !file.exists(file)) stop("boom #", ii)
      ii
    }))
    resolve(fs)

    res <- tryCatch(value(fs, drop = TRUE, inorder = inorder), error = identity)
    stopifnot(
      inherits(res, "error"),
      grepl("boom", conditionMessage(res)),
      identical(is_dropped(fs), c(TRUE, FALSE, FALSE))
    )

    ## The failed ones can be relaunched
    file.create(file)
    fs <- lapply(fs[2:3], FUN = reset)
    stopifnot(identical(value(fs, drop = TRUE, inorder = inorder), list(2L, 3L)))
    stopifnot(all(is_dropped(fs)))
    file.remove(file)

    ## With signal = FALSE, the error is the value
    fs <- list(future(1L), future(stop("boom")))
    vs <- value(fs, drop = TRUE, inorder = inorder, signal = FALSE)
    stopifnot(inherits(vs[[2]], "error"), all(is_dropped(fs)))
  } ## for (inorder ...)

  message(sprintf("- plan('%s') ... done", strategy))
} ## for (strategy ...)

message("*** value(<list>, drop = TRUE) - failed futures ... DONE")

plan(sequential)
