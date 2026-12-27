#' @tags futureSessionInfo
#' @tags sequential

library(future)

message("*** futureSessionInfo() ...")

message(" - test = FALSE")
futureSessionInfo(test = FALSE)

message(" - test = TRUE")
futureSessionInfo(test = TRUE)

message(" - R option 'future.plan'")
plans <- list(
  list(value = NULL, expected = "<not set>"),
  list(value = "sequential", expected = sQuote("sequential")),
  list(value = c("sequential", "multisession"), expected = paste(sQuote(c("sequential", "multisession")), collapse = ", ")),
  list(value = sequential, expected = "<sequential>"),
  list(value = tweak(multisession, workers = 2L), expected = "<multisession>"),
  list(value = list(sequential, "multisession"), expected = paste0("<sequential>, ", sQuote("multisession")))
)
oopts <- options(future.plan = NULL)
for (plan in plans) {
  options(future.plan = plan[["value"]])
  msgs <- character(0L)
  withCallingHandlers({
    futureSessionInfo(test = FALSE)
  }, message = function(m) {
    msgs <<- c(msgs, conditionMessage(m))
  })
  lines <- unlist(strsplit(msgs, split = "\n", fixed = TRUE))
  line <- grep("- future.plan=", lines, fixed = TRUE, value = TRUE)
  stopifnot(identical(line, paste0("- future.plan=", plan[["expected"]])))
}
options(oopts)

message("*** futureSessionInfo() ... DONE")

