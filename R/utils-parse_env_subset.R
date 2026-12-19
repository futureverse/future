## Parse an expression that identifies a variable or an element in an
## environment, e.g. `a`, "a", `e$a`, `e[["a"]]`, and `e["a"]`
##
## This is a light-weight version of listenv::parse_env_subset(), which
## is used when the target is a regular environment. If the target is a
## list environment ('listenv'), then listenv::parse_env_subset() is used,
## so that the 'listenv' package is only needed when such objects are used.
## The returned object is identical to the one returned by listenv.
parse_env_subset <- function(expr, envir = parent.frame(), substitute = TRUE) {
  if (substitute) expr <- substitute(expr)

  ## Is the target a list environment?
  container <- envir
  if (is.call(expr) && length(expr) >= 3L) {
    objname <- deparse(expr[[2]])
    if (exists(objname, envir = envir, inherits = TRUE)) {
      container <- get(objname, envir = envir, inherits = TRUE)
    }
  }
  if (inherits(container, "listenv")) {
    return(listenv::parse_env_subset(expr, envir = envir, substitute = FALSE))
  }

  code <- paste(deparse(expr), collapse = "")

  res <- list(
    envir = envir,
    name = "",
    op = NULL,
    subset = NULL,
    idx = NA_integer_,
    exists = NA,
    code = code
  )

  if (is.symbol(expr)) {
    res[["name"]] <- deparse(expr)
  } else if (is.character(expr)) {
    if (length(expr) > 1L) {
      stopf("Does not specify a single name, but %d: %s", length(expr), hpaste(sQuote(expr)), call. = FALSE)
    }
    res[["name"]] <- expr
  } else if (is.numeric(expr)) {
    if (length(expr) > 1L) {
      stopf("Does not specify a single index, but %d: %s", length(expr), hpaste(sQuote(expr)), call. = FALSE)
    }
    res[["subset"]] <- list(expr)
  } else {
    n <- length(expr)
    if (!is.call(expr) || n < 3L) {
      stopf("Invalid syntax: %s", sQuote(code), call. = FALSE)
    }

    op <- as.character(expr[[1]])
    res[["op"]] <- op
    if (op == "$" && n > 3L) {
      stopf("Invalid syntax: %s", sQuote(code), call. = FALSE)
    } else if (!is.element(op, c("$", "[[", "["))) {
      stopf("Invalid syntax: %s", sQuote(code), call. = FALSE)
    }

    objname <- deparse(expr[[2]])
    if (!exists(objname, envir = envir, inherits = TRUE)) {
      stopf("Object %s not found: %s", sQuote(objname), sQuote(code), call. = FALSE)
    }
    obj <- get(objname, envir = envir, inherits = TRUE)
    if (!is.environment(obj)) {
      stopf("Subsetting can not be done on a %s; only to an environment: %s", sQuote(mode(obj)), sQuote(code), call. = FALSE)
    }
    res[["envir"]] <- obj

    is_empty <- local({
      symbol <- alist(empty = )
      function(x) identical(x, symbol$empty)
    })

    subset <- list()
    for (kk in 3:n) {
      if (is_empty(expr[[kk]])) {
        subset_kk <- NULL
      } else {
        subset_kk <- expr[[kk]]
      }

      if (is.symbol(subset_kk)) {
        subset_kk <- deparse(subset_kk)
        if (op != "$") {
          if (!exists(subset_kk, envir = envir, inherits = TRUE)) {
            stopf("Object %s not found: %s", sQuote(subset_kk), sQuote(code), call. = FALSE)
          }
          subset_kk <- get(subset_kk, envir = envir, inherits = TRUE)
        }
      } else if (is.language(subset_kk)) {
        subset_kk <- eval(subset_kk, envir = envir, enclos = baseenv())
      }

      if (is_empty(expr[[kk]])) {
        subset[kk - 2L] <- list(NULL)
      } else {
        if (is.null(subset_kk)) subset_kk <- integer(0L)
        subset[[kk - 2L]] <- subset_kk
      }
    }
    res[["subset"]] <- subset
  }

  subset <- res[["subset"]]
  if (!is.null(subset)) {
    if (!is.list(subset)) {
      stopf("INTERNAL ERROR (expected 'subset' to be a list): %s", sQuote(code), call. = FALSE)
    }
    if (length(subset) == 0L) {
      stopf("Subsetting of at least one element is required: %s", sQuote(code), call. = FALSE)
    }

    op <- res[["op"]]
    if (is.null(op)) op <- "[["

    for (kk in seq_along(subset)) {
      subset_kk <- subset[[kk]]
      if (op == "[[" && length(subset_kk) == 0L) {
        if (is.null(subset_kk)) {
          stopf("Invalid subset for dimension #%d. Subset must not be missing: %s", kk, sQuote(code), call. = FALSE)
        }
        stopf("Invalid subset for dimension #%d. Subset must not be empty: %s", kk, sQuote(code), call. = FALSE)
      } else if (is.null(subset_kk)) {
        ## Missing subset, e.g. x[]
      } else if (any(is.na(subset_kk))) {
        stopf("Invalid subsetting for dimension #%d. Subset must not contain missing values: %s", kk, sQuote(code), call. = FALSE)
      } else if (is.character(subset_kk)) {
        if (!all(nzchar(subset_kk))) {
          stopf("Invalid subset for dimension #%d. Subset must not contain empty names: %s", kk, sQuote(code), call. = FALSE)
        }
      } else if (is.numeric(subset_kk)) {
        subset[[kk]] <- trunc(subset_kk)
      } else {
        stopf("Invalid subset for dimension #%d of type %s: %s", kk, sQuote(typeof(subset_kk)), sQuote(code), call. = FALSE)
      }
    }
    res[["subset"]] <- subset

    ## Subsetting a regular environment
    if (length(subset) > 1L) {
      stopf("Invalid subset: %s", sQuote(code), call. = FALSE)
    }
    subset <- subset[[1L]]
    if (length(subset) > 1L) {
      stopf("Wrong arguments for subsetting an environment: %s", sQuote(code), call. = FALSE)
    }
    if (!is.character(subset)) {
      stopf("Wrong arguments for subsetting an environment: %s", sQuote(code), call. = FALSE)
    }
    res[["name"]] <- subset
  }

  if (length(res[["name"]]) == 0L) res[["name"]] <- ""

  ## Zero-length character subset, e.g. e[character(0)]
  if (length(res[["subset"]]) == 1L && identical(res[["op"]], "[") &&
      !nzchar(res[["name"]])) {
    stopf("Invalid subset: %s", sQuote(code), call. = FALSE)
  }

  ## Does the variable exist?
  inherits <- is.null(res[["op"]])
  res[["exists"]] <- exists(res[["name"]], envir = res[["envir"]], inherits = inherits)

  stop_if_not(is.environment(res[["envir"]]))
  stop_if_not(is.character(res[["name"]]))
  stop_if_not(is.null(res[["subset"]]) || is.list(res[["subset"]]))
  stop_if_not(is.logical(res[["exists"]]), !anyNA(res[["exists"]]))

  res
} ## parse_env_subset()
