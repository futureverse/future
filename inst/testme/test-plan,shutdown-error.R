#' @tags plan
#' @tags detritus-files
#' @tags immediateCondition
#' @tags multisession multicore

library(future)

message("*** plan() - switch backend when polling a future gives an error ...")

strategies <- "multisession"
if (parallelly::supportsMulticore()) strategies <- c(strategies, "multicore")

for (strategy in strategies) {
  message(sprintf("- plan('%s') ...", strategy))
  plan(strategy, workers = 2L)

  ## An immediate warning, which is relayed while the future is still running
  f1 <- future({
    cond <- simpleWarning("Immediate warning")
    class(cond) <- c("immediateCondition", class(cond))
    warning(cond)
    Sys.sleep(30)
    1
  })
  f2 <- future({ Sys.sleep(30); 2 })

  ## Give the first future time to send the warning
  Sys.sleep(1.0)

  ## Turn relayed warnings into errors
  oopts <- options(warn = 2L)
  res <- tryCatch(plan(sequential), error = identity)
  options(oopts)
  print(res)
  stopifnot(
    !inherits(res, "error"),
    inherits(plan("next"), "sequential"),
    f1[["state"]] %in% c("canceled", "interrupted"),
    f2[["state"]] %in% c("canceled", "interrupted")
  )

  ## New futures work
  stopifnot(value(future(42)) == 42)

  message(sprintf("- plan('%s') ... DONE", strategy))
}

message("*** plan() - switch backend when polling a future gives an error ... DONE")
