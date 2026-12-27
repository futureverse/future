#' @tags relaying
#' @tags detritus-files
#' @tags sequential multisession multicore

## When one of the futures in a list fails, value() must still relay the
## output and conditions of the completed ones, and in the order of the list

library(future)
options(future.debug = FALSE)

strategies <- supportedStrategies()

## IMPORTANT: Skip when testing with 'covr', because value() cancels the
## still-running futures when one of them fails, which terminates their
## workers. See 'test-value-error-cancels-set.R' for details
if (covr_testing) {
  message("Skipping, because covr is used for testing")
  strategies <- character(0L)
}

say <- function(x) {
  cat(x, "\n", sep = "")
  message(x)
}

wait_for <- function(file) {
  t_max <- Sys.time() + 60
  while (!file.exists(file) && Sys.time() < t_max) Sys.sleep(0.01)
}

## Calls value() and returns the standard output and the messages relayed
record_value <- function(...) {
  messages <- character(0L)
  stdout <- utils::capture.output({
    res <- withCallingHandlers({
      tryCatch(value(...), error = identity)
    }, message = function(m) {
      messages <<- c(messages, sub("\n$", "", conditionMessage(m)))
      invokeRestart("muffleMessage")
    })
  })
  list(value = res, stdout = stdout, messages = messages)
}

message("*** value() - relaying when a future fails ...")

for (strategy in strategies) {
  message(sprintf("- plan('%s') ...", strategy))
  if (strategy == "sequential") {
    plan(sequential)
  } else {
    plan(strategy, workers = 2L)
  }

  for (drop in c(FALSE, TRUE)) {
    message(sprintf("  - run-time error, drop = %s", drop))
    never <- tempfile()

    if (strategy == "sequential") {
      a <- future(NULL)
    } else {
      ## Still running when 'c' fails, and will therefore be canceled
      a <- future({ wait_for(never); say("A") })
    }
    ## These are all completed when value() is called
    b <- resolve(future(say("B")), result = TRUE)
    c <- resolve(future({ say("C"); stop("boom") }), result = TRUE)
    d <- resolve(future(say("D")), result = TRUE)

    res <- record_value(list(a, b, c, d), drop = drop)
    str(res[c("stdout", "messages")])
    stopifnot(
      inherits(res[["value"]], "error"),
      conditionMessage(res[["value"]]) == "boom",
      identical(res[["stdout"]], c("B", "C", "D")),
      identical(res[["messages"]], c("B", "C", "D"))
    )
  } ## for (drop ...)

  if (strategy != "sequential") {
    message("  - crashed worker")
    never <- tempfile()
    go <- tempfile()

    ## These are completed when value() is called
    c <- resolve(future(say("C")), result = TRUE)
    d <- resolve(future(say("D")), result = TRUE)
    ## This is still running when 'b' crashes
    a <- future({ wait_for(never); say("A") })
    ## This crashes after value() has collected 'c' and 'd'
    b <- future({ wait_for(go); Sys.sleep(0.5); tools::pskill(Sys.getpid()) })

    file.create(go)
    res <- record_value(list(a, b, c, d))
    str(res[c("stdout", "messages")])
    stopifnot(
      inherits(res[["value"]], "FutureInterruptError"),
      identical(res[["stdout"]], c("C", "D")),
      identical(res[["messages"]], c("C", "D"))
    )
    unlink(go)
  }

  message(sprintf("- plan('%s') ... done", strategy))
} ## for (strategy ...)

message("*** value() - relaying when a future fails ... DONE")

plan(sequential)
