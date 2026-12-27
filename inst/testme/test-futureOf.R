#' @tags futureOf
#' @tags environment
#' @tags sequential

library(future)

message("*** futureOf() ...")

a %<-% { 1 } %lazy% TRUE

f1 <- futureOf("a")
print(f1)
f2 <- futureOf(a)
print(f2)
stopifnot(identical(f2, f1))

## Get all futures in the current environment
fs <- futureOf(drop = TRUE)
print(fs)
stopifnot(
  is.list(fs),
  length(fs) == 3L,
  all(names(fs) %in% c("a", "f1", "f2"))
)

## Non-existing object
res <- tryCatch(futureOf("non-exiting-object", mustExist = TRUE), error = identity)
stopifnot(inherits(res, "error"))

message("*** futureOf() - argument 'default' ...")

not_a_future <- 1

## A non-existing variable and a variable that is not a future
for (name in c("non-existing-object", "not_a_future")) {
  ## The default is NA
  res <- do.call(futureOf, args = list(name, mustExist = FALSE))
  stopifnot(is.na(res), is.character(attr(res, "reason")))

  res <- do.call(futureOf, args = list(name, mustExist = FALSE, default = 42))
  stopifnot(res == 42, is.character(attr(res, "reason")))

  ## NULL cannot have attributes
  res <- do.call(futureOf, args = list(name, mustExist = FALSE, default = NULL))
  stopifnot(is.null(res))
}

## All variables in an environment or a list environment
env <- new.env()
env$x <- 1
env$f <- f1
res <- futureOf(envir = env, default = NULL)
stopifnot(
  is.list(res),
  setequal(names(res), c("x", "f")),
  is.null(res[["x"]]),
  identical(res[["f"]], f1)
)

env <- listenv::listenv(x = 1, f = f1)
res <- futureOf(envir = env, default = NULL)
stopifnot(
  is.list(res),
  identical(names(res), c("x", "f")),
  is.null(res[["x"]]),
  identical(res[["f"]], f1)
)

message("*** futureOf() - argument 'default' ... DONE")

message("*** futureOf() ... DONE")

