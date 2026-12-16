#' @tags interrupt
#' @tags detritus-files
#' @tags multisession multicore
#' @tags skip_on_cran

library(future)
options(future.debug = FALSE)

strategies <- supportedStrategies()
strategies <- setdiff(strategies, "sequential")

## IMPORTANT: Skip when testing with 'covr', see test-value-error-cancels-set.R
if (covr_testing) {
  message("Skipping, because covr is used for testing")
  strategies <- character(0L)
}

for (strategy in strategies) {
  message(sprintf("plan('%s') ...", strategy))
  plan(strategy)

  message("Create an environment with future assignments, where one produces an error")
  e <- new.env()
  e$a %<-% { Sys.sleep(0.5); stop("boom") }
  e$b %<-% { Sys.sleep(5); 2 }
  e$c <- 3

  message("Assert there is an error")
  vs <- tryCatch(value(e), error = identity)
  print(vs)
  stopifnot(
    inherits(vs, "error"),
    !inherits(vs, "FutureError"),
    conditionMessage(vs) == "boom"
  )

  ## Assert that value() canceled the still-running future 'b', just as
  ## value() does for a list of futures, instead of leaving it running
  message("Assert that all futures are resolved by value()")
  fs <- futures(e)
  rs <- resolved(fs[["b"]])
  print(rs)
  stopifnot(rs)

  message(sprintf("plan('%s') ... done", strategy))
}

plan(sequential)
