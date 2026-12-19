#' @tags futureAssign futureOf listenv environment

library(future)
if (requireNamespace("listenv", quietly = TRUE)) {

  parse_env_subset <- get("parse_env_subset", envir = asNamespace("future"), inherits = TRUE)
  parse_env_subset_listenv <- listenv::parse_env_subset
  stopifnot(!identical(parse_env_subset, parse_env_subset_listenv))

  ## Evaluate both implementations and compare results or error messages
  compare <- function(expr, envir) {
    expr <- substitute(expr)
    res <- tryCatch(parse_env_subset(expr, envir = envir, substitute = FALSE),
                    error = function(e) conditionMessage(e))
    res0 <- tryCatch(parse_env_subset_listenv(expr, envir = envir, substitute = FALSE),
                     error = function(e) conditionMessage(e))
    if (!identical(res, res0)) {
      message("Expression: ", paste(deparse(expr), collapse = ""))
      message("future:")
      str(res)
      message("listenv:")
      str(res0)
      stop("parse_env_subset() differs from listenv::parse_env_subset()")
    }
    invisible(res)
  }

  message("*** parse_env_subset() ...")

  env <- new.env()
  env$a <- 1
  env$b <- 2
  env$e <- new.env()
  env$e$x <- 3
  env$l <- list(a = 1)
  env$name <- "a"
  env$names <- c("a", "b")
  env$ff <- future(42, lazy = TRUE)
  e <- env$e

  message("- plain environment ...")
  local({
    ## Names and indices
    compare(a, env)
    compare(b, env)
    compare(unknown, env)
    compare("a", env)
    compare("unknown", env)
    compare(c("a", "b"), env)
    compare(1, env)
    compare(c(1, 2), env)
    compare(1L, env)
    compare(NA_character_, env)
    compare("", env)
    compare(TRUE, env)

    ## Subsetting
    compare(e$x, env)
    compare(e$unknown, env)
    compare(e$"x", env)
    compare(e[["x"]], env)
    compare(e[["unknown"]], env)
    compare(e["x"], env)
    compare(e["unknown"], env)
    compare(e[name], env)
    compare(e[[name]], env)
    compare(e[paste0("", "x")], env)
    compare(e[[paste0("", "x")]], env)

    ## Invalid subsetting
    compare(e[c("x", "y")], env)
    compare(e[[c("x", "y")]], env)
    compare(e[names], env)
    compare(e[[names]], env)
    compare(e[1], env)
    compare(e[[1]], env)
    compare(e[1:2], env)
    compare(e[NA], env)
    compare(e[NA_character_], env)
    compare(e[[NA_character_]], env)
    compare(e[""], env)
    compare(e[[""]], env)
    compare(e[], env)
    compare(e[[]], env)
    compare(e[NULL], env)
    compare(e[[NULL]], env)
    compare(e[TRUE], env)
    compare(e[1, 2], env)
    compare(e[["x", "y"]], env)
    compare(e$x$y, env)
    compare(e[["x"]][["y"]], env)
    compare(e$"x"[1], env)
    if (packageVersion("listenv") > "1.1.0") {
      compare(e[character(0)], env)
    } else {
      res <- tryCatch(parse_env_subset(e[character(0)], envir = env), error = identity)
      stopifnot(inherits(res, "error"), grepl("Invalid subset", conditionMessage(res), fixed = TRUE))
    }
    compare(e[[character(0)]], env)

    ## Invalid targets
    compare(l$a, env)
    compare(l[["a"]], env)
    compare(nonexisting$a, env)
    compare(nonexisting[["a"]], env)
    compare(e[nonexisting], env)
    compare(e[[nonexisting]], env)
    compare(e@x, env)
    compare(e + 1, env)
    compare(sum(e), env)
    compare(a + b, env)
    compare(NULL, env)
    compare(list(), env)
    compare(function() NULL, env)
  })

  message("- global environment ...")
  compare(a, globalenv())
  compare(parse_env_subset, globalenv())

  message("- list environment ...")
  lenv <- listenv::listenv()
  lenv$a <- 1
  lenv$b <- 2
  lenv[[3]] <- 3
  lenv2 <- listenv::listenv(x = 1, y = 2, z = 3)
  lenv3 <- listenv::listenv()
  lenv3[1:6] <- 1:6
  dim(lenv3) <- c(2, 3)
  penv <- new.env()
  penv$lenv <- lenv
  penv$lenv2 <- lenv2
  penv$lenv3 <- lenv3
  penv$e <- e
  local({
    ## Target is a list environment
    compare(a, lenv)
    compare("a", lenv)
    compare(1, lenv)
    compare(10, lenv)
    compare(lenv$a, penv)
    compare(lenv$c, penv)
    compare(lenv$unknown, penv)
    compare(lenv[["a"]], penv)
    compare(lenv[[1]], penv)
    compare(lenv[[3]], penv)
    compare(lenv[[10]], penv)
    compare(lenv[[0]], penv)
    compare(lenv[[-1]], penv)
    compare(lenv[1], penv)
    compare(lenv[1:2], penv)
    compare(lenv[-1], penv)
    compare(lenv[c(1, 3)], penv)
    compare(lenv["a"], penv)
    compare(lenv[c("a", "b")], penv)
    compare(lenv2[["y"]], penv)
    compare(lenv2["z"], penv)
    compare(lenv2[c("x", "unknown")], penv)
    compare(lenv[], penv)
    compare(lenv[[]], penv)
    compare(lenv[NA], penv)
    compare(lenv3[1, 2], penv)
    compare(lenv3[[2, 3]], penv)
    compare(lenv3[, 2], penv)
    compare(lenv3[1, ], penv)
    compare(lenv3[1, 2, 3], penv)
    compare(lenv3[[3, 1]], penv)
    compare(lenv3[[0, 1]], penv)

    ## Target is a plain environment inside a list environment
    compare(e$x, penv)
  })

  message("*** parse_env_subset() ... DONE")
} ## if (requireNamespace("listenv", quietly = TRUE))
