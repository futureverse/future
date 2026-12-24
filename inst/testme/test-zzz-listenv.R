#' @tags listenv
#' @tags futureAssign futureOf futures resolve resolved value cancel backtrace
#' @tags globals rng demo
#' @tags sequential multisession multicore

## All tests that involve the 'listenv' package are in this file, because
## 'listenv' is an optional package. Corresponding tests for lists and regular
## environments are in the test files of the functions being tested.

library(future)
options(future.debug = FALSE)

## NOTE: Do not attach 'listenv' here, because list environments should work
## also when 'listenv' is only loaded
if (requireNamespace("listenv", quietly = TRUE)) {
  message("*** %<-% to listenv ...")

  local({
    ## - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    ## Future assignment via infix operator
    ## - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    z <- listenv::listenv()
    stopifnot(length(names(z)) == 0)

    message("*** %<-% to listenv: Assign by index")
    z[[1]] %<-% { 2 } %lazy% TRUE
    stopifnot(length(z) == 1)
    stopifnot(length(names(z)) == 0)

    z[[1]] %<-% { 2 } %lazy% TRUE
    stopifnot(length(z) == 1)
    stopifnot(length(names(z)) == 0)

    z[[4]] %<-% { "async!" } %lazy% TRUE
    stopifnot(length(z) == 4)
    stopifnot(length(names(z)) == 0)

    message("*** %<-% to listenv: Update names")
    names(z) <- c("A", "B", "C", "D")
    stopifnot(identical(names(z), c("A", "B", "C", "D")))


    message("*** %<-% to listenv: Assign by name (existing)")
    z$B %<-% { TRUE } %lazy% TRUE
    stopifnot(length(z) == 4)
    stopifnot(identical(names(z), c("A", "B", "C", "D")))

    y <- as.list(z)
    str(y)
    stopifnot(length(y) == 4)
    stopifnot(identical(names(y), c("A", "B", "C", "D")))


    message("*** %<-% to listenv: Asserting no name clashes among futures")
    u <- listenv::listenv()
    u$a %<-% { 1 } %lazy% TRUE
    stopifnot(identical(names(u), "a"))
    fu <- futureOf(u$a)

    v <- listenv::listenv()
    v$a %<-% { 2 } %lazy% TRUE
    stopifnot(identical(names(v), "a"))
    fv <- futureOf(v$a)
    stopifnot(!identical(fu, fv))

    fu <- futureOf(u$a)
    stopifnot(!identical(fu, fv))

    stopifnot(identical(u$a, 1))
    stopifnot(identical(v$a, 2))


    message("*** %<-% to listenv: multiple dimensions ...")

    x0 <- list()
    length(x0) <- 6
    dim(x0) <- c(3, 2)

    x <- listenv::listenv()
    length(x) <- 6
    dim(x) <- c(3, 2)

    for (cc in 1:ncol(x)) {
      for (rr in 1:nrow(x)) {
        x0[[rr, cc]] <- sprintf("(%s, %s)", rr, cc)
        x[[rr, cc]] %<-% sprintf("(%s, %s)", rr, cc) %lazy% TRUE
      }
    }

    y <- as.list(x)
    dim(y) <- dim(x)
    stopifnot(identical(y, x0))

    message("*** %<-% to listenv: multiple dimensions ... DONE")
  })

  message("*** %<-% to listenv ... DONE")


  message("*** %<-% to listenv - with errors ...")

  local({
    for (cores in 1:availCores) {
      options(mc.cores = cores)
      for (strategy in supportedStrategies(cores)) {
        message(sprintf("- plan('%s') ...", strategy))
        plan(strategy)

        y <- listenv::listenv()
        for (ii in 1:3) {
          y[[ii]] %<-% {
            if (ii %% 2 == 0) stop("Woops!")
            ii
          }
        }
        res <- tryCatch(as.list(y), error = identity)
        stopifnot(inherits(res, "error"))
        z <- y[c(1, 3)]
        z <- unlist(z)
        stopifnot(all(z == c(1, 3)))
        res <- tryCatch(y[[2]], error = identity)
        stopifnot(inherits(res, "error"))
        res <- tryCatch(y[1:2], error = identity)
        stopifnot(inherits(res, "error"))
      } ## for (strategy ...)
    } ## for (cores ...)
    plan(sequential)
  })

  message("*** %<-% to listenv - with errors ... DONE")


  message("*** futureOf() with listenv ...")

  local({
    message("*** futureOf() with listenv - future assignments ...")

    x <- listenv::listenv()
    x$a %<-% { 1 } %lazy% TRUE

    f1 <- futureOf("a", envir = x)
    print(f1)
    f2 <- futureOf(a, envir = x)
    f3 <- futureOf(1, envir = x)
    f4 <- futureOf(x[["a"]])
    f5 <- futureOf(x$a)
    f6 <- futureOf(x[[1]])
    stopifnot(identical(f2, f1), identical(f3, f2), identical(f4, f3),
              identical(f5, f4), identical(f6, f5))

    x[[3]] %<-% { 3 } %lazy% TRUE
    x$d %<-% { 4 } %lazy% TRUE
    x[[5]] <- 5

    ## Identify all futures
    fs <- futureOf(envir = x)
    print(fs)
    stopifnot(identical(names(fs), names(x)))
    stopifnot(identical(fs$a, f1))
    stopifnot(identical(fs[[3]], futureOf(3L, envir = x)))
    stopifnot(identical(fs$d, futureOf("d", envir = x)))

    fsD <- futureOf(envir = x, drop = TRUE)
    print(fsD)
    stopifnot(all(sapply(fsD, FUN = inherits, "Future")))
    stopifnot(!identical(fsD, fs))

    message("*** futureOf() with listenv - future assignments ... DONE")


    message("*** futureOf() with listenv - futures ...")

    x <- listenv::listenv()
    x$a <- future({ 1 }, lazy = TRUE)

    f1 <- futureOf("a", envir = x)
    print(f1)
    stopifnot(identical(f1, x$a))
    f2 <- futureOf(a, envir = x)
    stopifnot(identical(f2, x$a))
    f3 <- futureOf(1, envir = x)
    stopifnot(identical(f3, x$a))
    f4 <- futureOf(x[["a"]])
    stopifnot(identical(f4, x$a))
    f5 <- futureOf(x$a)
    stopifnot(identical(f5, x$a))
    f6 <- futureOf(x[[1]])
    stopifnot(identical(f6, x$a))

    x[[3]] <- future({ 3 }, lazy = TRUE)
    x$d <- future({ 4 }, lazy = TRUE)
    x[[5]] <- 5

    ## Identify all futures
    fs <- futureOf(envir = x)
    print(fs)
    stopifnot(identical(names(fs), names(x)))
    stopifnot(identical(fs$a, f1))
    stopifnot(identical(fs[[3]], futureOf(3L, envir = x)))
    stopifnot(identical(fs$d, futureOf("d", envir = x)))

    fsD <- futureOf(envir = x, drop = TRUE)
    print(fsD)
    stopifnot(all(sapply(fsD, FUN = inherits, "Future")))
    stopifnot(!identical(fsD, fs))

    message("*** futureOf() with listenv - futures ... DONE")


    message("*** futureOf() with listenv - exceptions ...")

    ## Invalid subset
    res <- tryCatch(futureOf(x[[0]], mustExist = FALSE), error = identity)
    stopifnot(inherits(res, "error"))

    res <- tryCatch(futureOf(x[[0]], mustExist = TRUE), error = identity)
    stopifnot(inherits(res, "error"))

    ## Out-of-bound subscript, cf lists
    stopifnot(is.na(futureOf(x[[10]], mustExist = FALSE)))
    res <- tryCatch(futureOf(x[[10]], mustExist = TRUE), error = identity)
    stopifnot(inherits(res, "error"))

    ## Invalid subscript
    res <- tryCatch(futureOf(x[[1 + 2i]], mustExist = TRUE), error = identity)
    stopifnot(inherits(res, "error"))

    ## Non-existing object
    res <- tryCatch(futureOf(z[[1]], mustExist = TRUE), error = identity)
    stopifnot(inherits(res, "error"))

    message("*** futureOf() with listenv - exceptions ... DONE")
  })

  message("*** futureOf() with listenv ... DONE")


  message("*** parse_env_subset() with listenv ...")

  local({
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
    ## A variable that exists in the global environment
    assign("parse_env_subset_dummy", 42, envir = globalenv())
    res <- compare(parse_env_subset_dummy, globalenv())
    stopifnot(isTRUE(res[["exists"]]))
    rm(list = "parse_env_subset_dummy", envir = globalenv())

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
  })

  message("*** parse_env_subset() with listenv ... DONE")


  message("*** futures() / resolved() / value() with listenv ...")

  local({
    dims <- list(
      NULL,
      c(1, 6),
      c(2, 3),
      c(2, 3, 1),
      c(2, 1, 3, 1)
    )

    for (cores in 1:availCores) {
      options(mc.cores = cores)
      for (strategy in supportedStrategies(cores)) {
        message(sprintf("- plan('%s') ...", strategy))
        plan(strategy)

        for (dim in dims) {
          message("Dimensions: ", deparse(dim))

          ## Debug output only for the first set of dimensions, because
          ## it is costly, especially on MS Windows
          options(future.debug = is.null(dim))

          x <- listenv::listenv()
          x$a <- 1
          x$b <- future(2)
          x$c <- future(NULL)
          x$d %<-% { 4 }
          x[[6]] <- 6
          str(x)

          if (!is.null(dim)) {
            names <- names(x)
            dim(x) <- dim
            dimnames(x) <- lapply(dim, FUN = function(n) letters[1:n])
            names(x) <- names
          }

          for (fcn in list(futures, resolved, value)) {
            y <- fcn(x)
            str(y)
            stopifnot(
              length(y) == length(x),
              identical(names(y), names(x)),
              identical(dim(y), dim(x)),
              identical(dimnames(y), dimnames(x))
            )
          }
        } ## for (dim ...)
        options(future.debug = FALSE)
      } ## for (strategy ...)
    } ## for (cores ...)
    plan(sequential)
  })

  message("*** futures() / resolved() / value() with listenv ... DONE")


  message("*** value() with listenv ...")

  local({
    ## https://stat.ethz.ch/pipermail/r-devel/2025-March/083892.html
    ## Fixed in R-devel (>= 4.6.0) /HB 2025-03-23
    attr_on_primitive_is_error <- local({
      res <- NA
      function() {
        if (is.na(res)) {
          test <- tryCatch(structure(`+`, abc = TRUE), error = identity)
          res <<- inherits(test, "error")
          ## Undo
          if (!res) structure(`+`, abc = NULL)
        }
        res
      }
    })

    sleep <- function(n) Sys.sleep(0.01*n)

    for (strategy in supportedStrategies(cores = 2L)) {
      message(sprintf("- plan('%s') ...", strategy))
      plan(strategy)

      for (lazy in c(FALSE, TRUE)) {
        message(sprintf("- lazy = %s ...", lazy))

        message("  an empty listenv")
        truth <- list()
        x <- listenv::as.listenv(truth)
        y <- value(x)
        stopifnot(identical(y, truth))

        message("  a named listenv")
        truth <- list(a = 1, b = 2, c = 3)
        x <- listenv::as.listenv(truth)
        y <- value(x)
        stopifnot(identical(y, truth))

        message("  reducing a named listenv")
        truth <- list(a = 1, b = 2, c = 3)
        x <- listenv::as.listenv(truth)
        truth <- do.call(sum, args = truth)
        y <- value(x, reduce = `+`)
        stopifnot(identical(y, truth))

        message("  a named listenv mixed with values and futures")
        truth <- list(a = 1, b = 2, c = 3, d = 3, e = 42)
        x <- list(
          a = future({ sleep(1); 1 }, lazy = lazy),
          b = future(2, lazy = lazy),
          c = future(3, lazy = lazy),
          d = 3,
          e = 42
        )
        x <- listenv::as.listenv(x)
        y <- value(x)
        stopifnot(identical(y, truth))

        message("  reducing a named listenv mixed with values and futures")
        truth <- list(a = 1, b = 2, c = 3, d = 3, e = 42)
        x <- list(
          a = future({ sleep(1); 1 }, lazy = lazy),
          b = future(2, lazy = lazy),
          c = future(3, lazy = lazy),
          d = 3,
          e = 42
        )
        x <- listenv::as.listenv(x)
        truth <- do.call(sum, args = c(list(pi), truth))
        y <- value(x, reduce = structure(function(...) `+`(...), init = pi))
        stopifnot(identical(y, truth))

        message("  reducing a named listenv with 'init' attribute on primary function is an error")
        truth <- list(a = 1, b = 2, c = 3)
        x <- listenv::as.listenv(truth)
        y <- tryCatch({
          value(x, reduce = structure(`+`, init = 42))
        }, error = identity)
        stopifnot(inherits(y, "error"))
        if (!attr_on_primitive_is_error()) {
          void <- structure(`+`, init = NULL)  ## undo
        }

        message("  workaround for reducing a named listenv with 'init' attribute on primary function")
        truth <- list(a = 1, b = 2, c = 3)
        x <- listenv::as.listenv(truth)
        truth <- do.call(sum, args = c(list(pi), truth))
        y <- value(x, reduce = structure("+", init = pi))
        stopifnot(identical(y, truth))

        message("  a named listenv mixed with values and futures out of order")
        truth <- list(a = 3, b = 2, c = 1, d = data.frame(a = 1, b = 2), e = 42)
        x <- list(
          a = future({ sleep(2); 3 }, lazy = lazy),
          b = future({ sleep(1); 2 }, lazy = lazy),
          c = future({           1 }, lazy = lazy),
          d = data.frame(a = 1, b = 2),
          e = 42
        )
        x <- listenv::as.listenv(x)
        y <- value(x, inorder = FALSE)
        stopifnot(identical(y, truth))

        message("  a named listenv mixed with values and futures dropped")
        truth <- list(a = 3, b = 2, c = 1, d = data.frame(a = 1, b = 2), e = 42)
        x <- list(
          a = future({ sleep(2); 3 }, lazy = lazy),
          b = future({ sleep(1); 2 }, lazy = lazy),
          c = future({           1 }, lazy = lazy),
          d = data.frame(a = 1, b = 2),
          e = 42
        )
        x <- listenv::as.listenv(x)
        y <- value(x, drop = TRUE)
        stopifnot(identical(y, truth))

        message("  reducing a named listenv mixed with values and futures dropped out of order")
        truth <- list(a = 1, b = 2, c = 3, d = 3, e = 42)
        x <- list(
          a = future({ sleep(2); 3 }, lazy = lazy),
          b = future({ sleep(1); 2 }, lazy = lazy),
          c = future({           1 }, lazy = lazy),
          d = 3,
          e = 42
        )
        x <- listenv::as.listenv(x)
        truth <- do.call(sum, args = truth)
        y <- value(x, reduce = `+`, inorder = FALSE, drop = TRUE)
        stopifnot(identical(y, truth))

        res <- tryCatch(value(x), error = identity)
        stopifnot(
          inherits(res, "error"),
          inherits(res, "FutureError"),
          inherits(res, "FutureDroppedError")
        )

        message("  reducing a named listenv mixed with values and futures out of order with 'init' attribute")
        truth <- list(a = 1, b = 2, c = 3, d = 3, e = 42)
        x <- list(
          a = future({ sleep(2); 3 }, lazy = lazy),
          b = future({ sleep(1); 2 }, lazy = lazy),
          c = future({           1 }, lazy = lazy),
          d = 3,
          e = 42
        )
        x <- listenv::as.listenv(x)
        truth <- do.call(sum, args = c(list(pi), truth))
        y <- value(x, reduce = structure(function(...) `+`(...), init = pi), inorder = FALSE)
        stopifnot(identical(y, truth))
      } ## for (lazy ...)
    } ## for (strategy ...)
    plan(sequential)
  })

  message("*** value() with listenv ... DONE")


  message("*** value(..., idxs = ...) with listenv ...")

  local({
    mklistenv <- function() {
      x <- listenv::listenv()
      x$a <- future(10L)
      x$b <- future(20L)
      x$c <- future(30L)
      x
    }

    stopifnot(identical(unname(unlist(value(mklistenv(), idxs = c(1L, 3L)))),
                        c(10L, 30L)))
    stopifnot(identical(unname(unlist(value(mklistenv(), idxs = c("a", "c")))),
                        c(10L, 30L)))

    ## ... including the boundary cases
    stopifnot(length(value(mklistenv(), idxs = integer(0))) == 0L)

    res <- tryCatch(value(mklistenv(), idxs = 99L), error = identity)
    print(res)
    stopifnot(inherits(res, "error"), grepl("out of range", conditionMessage(res)))

    ## Without 'idxs' a listenv works too
    stopifnot(identical(unname(unlist(value(mklistenv()))), c(10L, 20L, 30L)))
  })

  message("*** value(..., idxs = ...) with listenv ... DONE")


  message("*** resolve() with listenv ...")

  local({
    sleep <- function(n) Sys.sleep(0.01*n)

    for (strategy in supportedStrategies()) {
      message(sprintf("- plan('%s') ...", strategy))
      plan(strategy)

      x <- listenv::listenv()
      y <- resolve(x)
      stopifnot(identical(y, x))

      x <- listenv::listenv()
      x$a <- 1
      x$b <- 2
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 0L)
      y <- resolve(x)
      stopifnot(identical(y, x))

      x <- listenv::listenv()
      x$a <- future(1)
      x$b <- future(2)
      x$c <- 3
      names <- names(x)
      dim(x) <- c(1, 3)
      names(x) <- names
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 2L)
      y <- resolve(x)
      stopifnot(identical(y, x))
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 2L)

      x <- listenv::listenv()
      x$a %<-% { 1 }
      x$b %<-% { 2 }
      x$c <- 3
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 2L)
      y <- resolve(x)  ## FIXME: Should not do value()!
      stopifnot(identical(y, x))
      #stopifnot(is.na(futureOf(x$a, mustExist = FALSE)))
      #stopifnot(is.na(futureOf(x$b, mustExist = FALSE)))
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 2L)

      x <- listenv::listenv()
      x$a <- future({ 1 })
      x$b %<-% { sleep(2); 2 }
      x$c %<-% { 3 }
      x$d <- 4
      names <- names(x)
      dim(x) <- c(2, 2)
      names(x) <- names
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 3L)
      y <- resolve(x, idxs = "a")
      stopifnot(identical(y, x))
      stopifnot(identical(futureOf(x$a, mustExist = FALSE), x$a))
      stopifnot(resolved(x$a))
      y <- resolve(x, idxs = "b")
      stopifnot(identical(y, x))
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 3L)

      idxs <- matrix(c(1, 2), ncol = 2L)
      y <- resolve(x, idxs = idxs)
      stopifnot(identical(y, x))
      #stopifnot(is.na(futureOf(x$c, mustExist = FALSE)))
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 3L)

      y <- resolve(x, idxs = 4L)
      stopifnot(identical(y, x))
      #stopifnot(is.na(futureOf(x[[4L]], mustExist = FALSE)))
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 3L)

      y <- resolve(x, idxs = names(x), result = TRUE)
      stopifnot(identical(y, x))
      stopifnot(length(futureOf(envir = x, drop = TRUE)) == 3L)

      y <- resolve(x, recursive = TRUE, result = TRUE)
      stopifnot(identical(y, x))

      ## Exceptions
      res <- tryCatch(y <- resolve(x, idxs = 0L), error = identity)
      stopifnot(inherits(res, "error"))

      res <- tryCatch(y <- resolve(x, idxs = "unknown"), error = identity)
      stopifnot(inherits(res, "error"))
    } ## for (strategy ...)
    plan(sequential)

    ## resolve() on containers with recursive >= 1 must not double-relay
    x <- listenv::listenv()
    x$a <- future({ cat("HELLO\n"); warning("WARN"); 42L })
    warns <- character(0L)
    out <- capture.output({
      withCallingHandlers({
        y <- resolve(x, recursive = 1, stdout = TRUE, signal = TRUE)
      }, warning = function(w) {
        warns <<- c(warns, conditionMessage(w))
        invokeRestart("muffleWarning")
      })
    })
    stopifnot(
      identical(out, "HELLO"),
      identical(warns, "WARN")
    )
  })

  message("*** resolve() with listenv ... DONE")


  message("*** resolve(..., idxs = ...) with listenv ...")

  local({
    state_of <- function(x) vapply(as.list(x), FUN = function(f) f[["state"]], FUN.VALUE = NA_character_)

    message("- list environment")
    x <- listenv::listenv(a = future(1, lazy = TRUE), b = future(2, lazy = TRUE), c = future(3, lazy = TRUE))
    y <- resolve(x, idxs = "a")
    print(state_of(x))
    stopifnot(
      identical(y, x),
      x$a$state == "finished", x$b$state == "created", x$c$state == "created"
    )
    y <- resolve(x, idxs = 3L)
    print(state_of(x))
    stopifnot(
      x$a$state == "finished", x$b$state == "created", x$c$state == "finished"
    )
    y <- resolve(x)
    print(state_of(x))
    stopifnot(all(state_of(x) == "finished"))

    message("- list environment with dimensions")
    x <- listenv::listenv()
    for (kk in 1:4) x[[kk]] <- future(kk, lazy = TRUE)
    dim(x) <- c(2L, 2L)
    y <- resolve(x, idxs = matrix(c(1L, 2L), ncol = 2L))
    states <- state_of(x)
    print(states)
    stopifnot(
      identical(dim(y), c(2L, 2L)),
      states[3] == "finished", all(states[-3] == "created")
    )
  })

  message("*** resolve(..., idxs = ...) with listenv ... DONE")


  message("*** cancel() with listenv ...")

  local({
    ## listenv with %<-% promises cancels without forcing promises and returns x invisibly
    le <- listenv::listenv()
    le[[1]] %<-% { 1L } %lazy% TRUE
    le[[2]] <- 2L
    le[[3]] <- list(future(3L, lazy = TRUE))
    f1 <- futureOf(le[[1]])
    res <- withVisible(cancel(le))
    stopifnot(
      !res$visible,
      identical(res$value, le),
      f1$state == "canceled",
      inherits(tryCatch(le[[1]], error = identity), "FutureCanceledError"),
      identical(le[[2]], 2L),
      le[[3]][[1]]$state == "canceled"
    )
  })

  message("*** cancel() with listenv ... DONE")


  message("*** backtrace() with listenv ...")

  local({
    lenv <- listenv::listenv()
    lenv[[1]] %<-% { 42L; stop("Woops") }
    lenv[[2]] %<-% { 42L; stop("Woops") }
    calls <- backtrace(lenv[[2]])
    print(calls)
    stopifnot(is.list(calls))
  })

  message("*** backtrace() with listenv ... DONE")


  message("*** %<-% to listenv - random number generation ...")

  local({
    okind <- RNGkind()

    ## Reference: explicit futures, or future assignments to a listenv
    fsample <- function(x, size = 4L, seed = NULL, what = c("future", "%<-%")) {
      what <- match.arg(what)

      ## Must use session-specific '.GlobalEnv' here
      .GlobalEnv <- globalenv()

      oseed <- .GlobalEnv$.Random.seed
      orng <- RNGkind("L'Ecuyer-CMRG")[1L]
      on.exit(RNGkind(orng))

      if (is.null(seed) || isFALSE(seed)) {
        res <- listenv::listenv()
        for (ii in seq_len(size)) {
          label <- sprintf("fsample_%d-%d", ii, sample.int(1e6, size = 1L))
          res[[ii]] %<-% { sample(x, size = 1L) } %seed% seed %label% label
        }
        return(as.list(res))
      }

      ## Reset state of random seed afterwards
      on.exit({
        if (is.null(oseed)) {
          rm(list = ".Random.seed", envir = .GlobalEnv, inherits = FALSE)
        } else {
          .GlobalEnv$.Random.seed <- oseed
        }
      }, add = TRUE)

      set.seed(seed)
      .seed <- .GlobalEnv$.Random.seed

      if (what == "future") {
        fs <- list()
        for (ii in seq_len(size)) {
          .seed <- parallel::nextRNGStream(.seed)
          fs[[ii]] <- future({ sample(x, size = 1L) }, seed = .seed)
        }
        value(fs)
      } else {
        res <- listenv::listenv()
        for (ii in seq_len(size)) {
          .seed <- parallel::nextRNGStream(.seed)
          res[[ii]] %<-% { sample(x, size = 1L) } %seed% .seed
        }
        as.list(res)
      }
    } ## fsample()

    ## Make sure there is a random seed
    dummy <- sample(0:3, size = 1L)
    seed0 <- globalenv()$.Random.seed

    plan(sequential)
    y0 <- fsample(0:3, seed = 42L, what = "future")

    ## WORKAROUND: fsample() triggers a R_FUTURE_GLOBALS_ONREFERENCE
    ##             warning.  Not sure why. /HB 2019-12-27
    ovalue <- Sys.getenv("R_FUTURE_GLOBALS_ONREFERENCE", NA_character_)

    for (cores in 1:availCores) {
      options(mc.cores = cores)
      strategies <- supportedStrategies(cores)

      ## IMPORTANT: Skip 'multicore' when testing with 'covr', because the forked
      ## workers exit without flushing their 'covr' trace files, which leaves
      ## truncated files behind that in turn break the coverage merge
      if (covr_testing) strategies <- setdiff(strategies, "multicore")

      for (strategy in strategies) {
        message(sprintf("- plan('%s') ...", strategy))
        plan(strategy)

        ## Fixed random seed; repeated to assert reproducibility
        for (kk in 1:2) {
          y <- fsample(0:3, seed = 42L, what = "%<-%")
          stopifnot(
            identical(y, y0),
            ## Assert that random seed is reset
            identical(globalenv()$.Random.seed, seed0),
            identical(RNGkind(), okind)
          )
        }

        ## No seed
        for (misuse in c("ignore", "warning", "error")) {
          options(future.rng.onMisuse = misuse)
          Sys.setenv("R_FUTURE_GLOBALS_ONREFERENCE" = "ignore")
          y <- tryCatch(
            fsample(0:3, seed = FALSE, what = "%<-%"),
            FutureWarning = identity,
            FutureError = identity,
            warning = function(w) {
              message("Caught an unexpected regular warning - escalating to an error")
              utils::str(w)
              stop(w)
            }
          )
          if (is.na(ovalue)) {
            Sys.unsetenv("R_FUTURE_GLOBALS_ONREFERENCE")
          } else {
            Sys.setenv("R_FUTURE_GLOBALS_ONREFERENCE" = ovalue)
          }
          print(y)
          if (misuse %in% c("warning", "error")) {
            stopifnot(
              inherits(y, misuse),
              inherits(y, "RngFutureCondition"),
              inherits(y, switch(misuse,
                warning = "RngFutureWarning",
                error   = "RngFutureError"
              ))
            )
          }

          ## seed = NULL equals seed = FALSE but without the check of misuse
          y <- fsample(0:3, seed = NULL, what = "%<-%")
          print(y)
        }
        options(future.rng.onMisuse = "ignore")
        assign(".Random.seed", seed0, envir = globalenv())
      } ## for (strategy ...)
    } ## for (cores ...)
    options(future.rng.onMisuse = NULL)
    plan(sequential)

    stopifnot(identical(RNGkind(), okind))
  })

  message("*** %<-% to listenv - random number generation ... DONE")


  message("*** Packages and globals with listenv ...")

  local({
    for (strategy in supportedStrategies()) {
      message(sprintf("- Strategy: %s ...", strategy))

      plan(strategy)

      for (attach in c(FALSE, TRUE)) {
        message(sprintf("- Attach 'listenv': %s", attach))
        if (attach) {
          library(listenv)
        } else {
          if ("package:listenv" %in% search()) {
            detach(package:listenv)
          }
        }
        message("Attached packages: ", paste(search(), collapse = ", "))

        f <- future({
          env <- listenv::listenv()
          env[[1]] <- 42L
          ## 'get_variable()' is a global variable that should
          ## only work if 'listenv' is attached, which it will
          ## only be if it is attached in the parent R session
          name <- get_variable(env, 1L)
          42L
        })

        v <- tryCatch(value(f), error = identity)
        print(v)
        if (attach) {
          stopifnot(v == 42L)
        } else {
          stopifnot(inherits(v, "error"))
        }
      } ## for (attach in ...)

      ## Export a listenv object as a global and use its S3 methods on the worker
      ## (requires 'listenv' namespace to be loaded on the worker even when
      ## 'future' does not import 'listenv' and 'listenv' is not attached)
      if ("package:listenv" %in% search()) detach(package:listenv)
      x <- listenv::listenv(a = 10L, b = 20L)
      f <- future({
        list(
          loaded = isNamespaceLoaded("listenv"),
          elem1 = x[[1]],
          len = length(x)
        )
      })
      res <- value(f)
      print(res)
      stopifnot(
        isTRUE(res[["loaded"]]),
        identical(res[["elem1"]], 10L),
        identical(res[["len"]], 2L)
      )

      message(sprintf("- Strategy: %s ... DONE", strategy))
    } ## for (strategy ...)
    plan(sequential)
  })

  message("*** Packages and globals with listenv ... DONE")


  ## Muffle warnings on setting R option 'future.globals.method',
  ## which are produced by the 'future' package
  if (getRversion() >= "4.0.0") {
    globalCallingHandlers(deprecatedWarning = function(w) {
      invokeRestart("muffleWarning")
    })
  }

  message("*** Tricky globals with %<-% to listenv ...")

  ## NOTE: This must be evaluated in the global environment, i.e. not via local(),
  ## because globals missed by the 'conservative' method are found only there
  oopts2 <- options(
    future.globals.resolve = TRUE,
    future.globals.onMissing = "error",
    future.globals.method = NULL
  )

  for (cores in 1:availCores) {
    options(mc.cores = cores)
    for (strategy in supportedStrategies(cores)) {
      plan(strategy)
      for (method in c("conservative", "ordered")) {
        message(sprintf("- plan('%s') with globals method '%s' ...", strategy, method))
        options(future.globals.method = method)

        res <- listenv::listenv()
        a <- 1
        for (ii in 1:3) {
          res[[ii]] %<-% {
            b <- a * ii
            a <- 0
            b
          }
        }
        rm(list = "a")

        res <- try(unlist(res), silent = TRUE)
        if (method == "conservative" && strategy %in% c("multisession", "cluster")) {
          str(list(res = res))
          stopifnot(inherits(res, "try-error"))
        } else {
          print(res)
          stopifnot(all(res == 1:3))
        }


        ## Same with forced lazy evaluation
        res <- listenv::listenv()
        a <- 1
        for (ii in 1:3) {
          res[[ii]] %<-% {
            b <- a * ii
            a <- 0
            b
          } %lazy% TRUE
        }
        rm(list = "a")

        res <- try(unlist(res), silent = TRUE)
        if (method == "conservative") {
          str(list(res = res))
          stopifnot(inherits(res, "try-error"))
        } else {
          print(res)
          stopifnot(all(res == 1:3))
        }
      } ## for (method ...)
    } ## for (strategy ...)
  } ## for (cores ...)
  plan(sequential)
  options(oopts2)

  message("*** Tricky globals with %<-% to listenv ... DONE")


  message("*** listenv as a global variable ...")

  stopifnot(!"package:listenv" %in% search())
  x <- listenv::listenv(a = 10L, b = 20L)
  truth <- list(length = 2L, names = c("a", "b"), first = 10L, b = 20L)

  for (strategy in supportedStrategies()) {
    message(sprintf("- plan('%s') ...", strategy))
    plan(strategy)
    for (lazy in c(FALSE, TRUE)) {
      f <- future({
        list(length = length(x), names = names(x), first = x[[1]], b = x$b)
      }, lazy = lazy)
      ## Only loaded, not attached, so should not be attached on the worker
      stopifnot(!"listenv" %in% f[["packages"]])
      v <- value(f)
      str(v)
      stopifnot(identical(v, truth))

      f <- future({ x; "package:listenv" %in% search() }, lazy = lazy)
      stopifnot(!value(f))
    }
  }
  plan(sequential)
  rm(list = "x")

  message("*** listenv as a global variable ... DONE")


  message("*** demo(fibonacci) ...")

  ## Temporarily protect against non-default R_FUTURE_PLAN
  oopts2 <- options(future.plan = NULL)
  demo("fibonacci", package = "future", ask = FALSE)
  options(oopts2)

  message("*** demo(fibonacci) ... DONE")
} else {
  message("*** demo(fibonacci) - without 'listenv' ...")

  res <- tryCatch(demo("fibonacci", package = "future", ask = FALSE), error = identity)
  stopifnot(inherits(res, "error"), grepl("listenv", conditionMessage(res), fixed = TRUE))

  message("*** demo(fibonacci) - without 'listenv' ... DONE")
} ## if (requireNamespace("listenv", quietly = TRUE))
