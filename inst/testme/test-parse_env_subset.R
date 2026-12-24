#' @tags futureAssign futureOf environment

library(future)

parse_env_subset <- get("parse_env_subset", envir = asNamespace("future"), inherits = TRUE)

message("*** parse_env_subset() ...")

env <- new.env()
env$a <- 1
env$b <- 2
env$e <- new.env()
env$e$x <- 3
env$l <- list(a = 1)
env$name <- "x"
env$names <- c("a", "b")

## Assert that an expression is parsed as expected
assert_parsed <- function(expr, envir, name, op = NULL, exists = TRUE, from = env) {
  expr <- substitute(expr)
  message("- ", paste(deparse(expr), collapse = ""))
  res <- parse_env_subset(expr, envir = from, substitute = FALSE)
  truth <- list(
    envir = envir,
    name = name,
    op = op,
    subset = if (!is.null(op)) list(name),
    idx = NA_integer_,
    exists = exists,
    code = paste(deparse(expr), collapse = "")
  )
  stopifnot(identical(res, truth))
}

## Assert that an expression gives an error
assert_error <- function(expr, pattern = NULL) {
  expr <- substitute(expr)
  message("- ", paste(deparse(expr), collapse = ""))
  res <- tryCatch(parse_env_subset(expr, envir = env, substitute = FALSE), error = identity)
  stopifnot(inherits(res, "error"))
  if (!is.null(pattern)) {
    stopifnot(grepl(pattern, conditionMessage(res), fixed = TRUE))
  }
}

message("*** parse_env_subset() - names ...")
assert_parsed(a, env, "a")
assert_parsed("a", env, "a")
assert_parsed(unknown, env, "unknown", exists = FALSE)
assert_parsed("unknown", env, "unknown", exists = FALSE)

message("*** parse_env_subset() - global environment ...")
assert_parsed(env, globalenv(), "env", from = globalenv())
assert_parsed(unknown, globalenv(), "unknown", exists = FALSE, from = globalenv())

message("*** parse_env_subset() - subsetting ...")
assert_parsed(e$x, env$e, "x", op = "$")
assert_parsed(e$"x", env$e, "x", op = "$")
assert_parsed(e$unknown, env$e, "unknown", op = "$", exists = FALSE)
assert_parsed(e[["x"]], env$e, "x", op = "[[")
assert_parsed(e[["unknown"]], env$e, "unknown", op = "[[", exists = FALSE)
assert_parsed(e["x"], env$e, "x", op = "[")
assert_parsed(e["unknown"], env$e, "unknown", op = "[", exists = FALSE)
assert_parsed(e[[name]], env$e, "x", op = "[[")
assert_parsed(e[name], env$e, "x", op = "[")
assert_parsed(e[[paste0("", "x")]], env$e, "x", op = "[[")
assert_parsed(e[paste0("", "x")], env$e, "x", op = "[")

message("*** parse_env_subset() - invalid subsetting ...")
wrong_args <- "Wrong arguments for subsetting an environment"
assert_error(1, wrong_args)
assert_error(1L, wrong_args)
assert_error(e[c("x", "y")], wrong_args)
assert_error(e[[c("x", "y")]], wrong_args)
assert_error(e[names], wrong_args)
assert_error(e[[names]], wrong_args)
assert_error(e[1], wrong_args)
assert_error(e[[1]], wrong_args)
assert_error(e[1:2], wrong_args)
assert_error(e[], wrong_args)
assert_error(e[NULL], wrong_args)
assert_error(e[NA], "must not contain missing values")
assert_error(e[NA_character_], "must not contain missing values")
assert_error(e[[NA_character_]], "must not contain missing values")
assert_error(e[""], "must not contain empty names")
assert_error(e[[""]], "must not contain empty names")
assert_error(e[[]], "must not be missing")
assert_error(e[[NULL]], "must not be empty")
assert_error(e[[character(0)]], "must not be empty")
assert_error(e[character(0)], "Invalid subset")
assert_error(e[TRUE], "Invalid subset for dimension #1 of type")
assert_error(e[1, 2], "Invalid subset")
assert_error(e[["x", "y"]], "Invalid subset")

message("*** parse_env_subset() - invalid targets and syntax ...")
assert_error(l$a, "Subsetting can not be done on a")
assert_error(l[["a"]], "Subsetting can not be done on a")
assert_error(nonexisting$a, "not found")
assert_error(nonexisting[["a"]], "not found")
assert_error(e[nonexisting], "not found")
assert_error(e[[nonexisting]], "not found")
assert_error(e$x$y, "not found")
assert_error(e[["x"]][["y"]], "not found")
assert_error(e$"x"[1], "not found")
assert_error("")
assert_error(c("a", "b"), "Invalid syntax")
assert_error(c(1, 2), "Invalid syntax")
assert_error(TRUE, "Invalid syntax")
assert_error(e@x, "Invalid syntax")
assert_error(e + 1, "Invalid syntax")
assert_error(sum(e), "Invalid syntax")
assert_error(a + b, "Invalid syntax")
assert_error(NULL, "Invalid syntax")
assert_error(list(), "Invalid syntax")
assert_error(function() NULL, "Invalid syntax")

message("*** parse_env_subset() ... DONE")
