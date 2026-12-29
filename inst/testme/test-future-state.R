#' @tags Future state
#' @tags sequential

library(future)

message("*** Assigning the state of a future ...")

plan(sequential)

oopts <- options(future.state.onInvalid = "warning")

message("- valid states")
states <- c("created", "submitted", "running", "finished", "failed", "canceled", "interrupted")
for (state in states) {
  f <- future(42L, lazy = TRUE)
  res <- tryCatch({ f$state <- state }, condition = identity)
  stopifnot(!inherits(res, "condition"), identical(f[["state"]], state))
}

message("- invalid states")
invalid <- list("abc", NA_character_, 1L, NULL, character(0L), c("a", "b"), c("finished", "failed"))
for (state in invalid) {
  message("  - ", deparse(state))
  f <- future(42L, lazy = TRUE)

  options(future.state.onInvalid = "warning")
  res <- tryCatch({ f$state <- state }, condition = identity)
  print(res)
  stopifnot(
    inherits(res, "FutureWarning"),
    length(conditionMessage(res)) == 1L,
    grepl("invalid value", conditionMessage(res))
  )

  ## The value is still assigned
  suppressWarnings({ f$state <- state })
  stopifnot(identical(f[["state"]], state))

  options(future.state.onInvalid = "error")
  f <- future(42L, lazy = TRUE)
  res <- tryCatch({ f$state <- state }, condition = identity)
  stopifnot(
    inherits(res, "FutureError"),
    length(conditionMessage(res)) == 1L,
    grepl("invalid value", conditionMessage(res))
  )
  stopifnot(identical(f[["state"]], "created"))

  options(future.state.onInvalid = "ignore")
  res <- tryCatch({ f$state <- state }, condition = identity)
  stopifnot(!inherits(res, "condition"), identical(f[["state"]], state))
}

options(oopts)

message("*** Assigning the state of a future ... DONE")
