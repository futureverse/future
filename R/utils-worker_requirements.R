## Asserts that the current R session, which typically is a parallel worker,
## meets a set of requirements
##
## @param requirements A named list of requirements, as returned by
## parse_worker_requirements().
##
## @param reason (optional) A string on why these are required.
##
## @return Nothing. If one or more requirements are not met, then a
## FutureLaunchError on all of them is signaled.
##
## An unknown type of requirement is considered not met. This happens when
## the main R session runs a newer version of 'future' than the worker does.
##
## WORKAROUND: This function must rely only on functions in packages that
## come with R, called as <pkg>::<name>(), because it is also injected into
## future expressions, cf. inject_assert_worker_requirements().
assert_worker_requirements <- function(requirements, reason = NULL) {
  ## Version constraints that are not met
  unmet_versions <- function(version, constraints) {
    ok <- base::vapply(constraints, FUN = function(constraint) {
      op <- base::get(constraint[["op"]], mode = "function", envir = base::baseenv())
      op(version, constraint[["version"]])
    }, FUN.VALUE = NA)
    base::names(constraints)[!ok]
  }

  ## Descriptions of the requirements that are not met
  find_unmet <- function(requirements) {
    unmet <- base::character(0L)
    for (type in base::names(requirements)) {
      requirement <- requirements[[type]]
      if (type == "R") {
        version <- base::getRversion()
        constraints <- unmet_versions(version, requirement)
        if (base::length(constraints) > 0L) {
          unmet <- base::c(unmet, base::sprintf("R (%s) is required, but it runs R %s", base::paste(constraints, collapse = ", "), base::as.character(version)))
        }
      } else if (type == "packages") {
        for (pkg in base::names(requirement)) {
          ## If loaded, the version in use may differ from the one installed
          version <- base::tryCatch({
            if (base::isNamespaceLoaded(pkg)) {
              base::package_version(base::getNamespaceVersion(pkg))
            } else {
              utils::packageVersion(pkg)
            }
          }, error = function(ex) NULL)
          if (base::is.null(version)) {
            unmet <- base::c(unmet, base::sprintf("package '%s' is required, but it is not installed", pkg))
            next
          }
          constraints <- unmet_versions(version, requirement[[pkg]])
          if (base::length(constraints) > 0L) {
            unmet <- base::c(unmet, base::sprintf("package '%s' (%s) is required, but it has version %s", pkg, base::paste(constraints, collapse = ", "), base::as.character(version)))
          }
        }
      } else if (type == "any_of") {
        ## Each alternative is by itself a set of requirements
        alternatives <- base::lapply(requirement, FUN = find_unmet)
        if (base::all(base::lengths(alternatives) > 0L)) {
          alternatives <- base::vapply(alternatives, FUN = base::paste, collapse = " and ", FUN.VALUE = "")
          unmet <- base::c(unmet, base::sprintf("at least one of %d alternatives is required, but none is met: %s", base::length(alternatives), base::paste(base::sprintf("[%d] %s", base::seq_along(alternatives), alternatives), collapse = ", ")))
        }
      } else {
        unmet <- base::c(unmet, base::sprintf("requirement of type '%s' is not supported by the version of 'future' it runs (%s)", type, base::getNamespaceVersion("future")))
      }
    }
    unmet
  }

  unmet <- find_unmet(requirements)
  if (base::length(unmet) > 0L) {
    msg <- base::sprintf(
      "The future was not evaluated, because the parallel worker (%s; pid %s) does not meet all requirements: %s",
      base::Sys.info()[["nodename"]], base::Sys.getpid(),
      base::paste(unmet, collapse = "; ")
    )
    if (!base::is.null(reason)) {
      msg <- base::sprintf("%s. Reason for requirements: %s", msg, reason)
    }
    base::stop(base::structure(
      class = base::c("FutureLaunchError", "FutureError", "error", "condition"),
      base::list(message = msg, call = NULL)
    ))
  }
}


## Validates and parses requirements in the main R session
##
## @param requirements A named list, where the names specify the types of
## requirements. The supported types are:
##
##  * `R`: A character vector of version constraints on R,
##    e.g. `c(">= 4.1.0", "< 5.0.0")`.
##
##  * `packages`: A named list, or a named character vector, of version
##    constraints on packages, e.g. `list(future = ">= 1.84.0")`.
##    Use `character(0L)` to require any version.
##
##  * `any_of`: An unnamed list of alternatives, where each alternative is a
##    named list of requirements, e.g.
##    `list(list(R = ">= 4.4.0"), list(packages = c(future = ">= 1.84.0")))`.
##    At least one of the alternatives must be met. Alternatives may be
##    nested, i.e. an alternative may have an `any_of` element.
##
## All requirements and all constraints must be met, except for `any_of`,
## where it is sufficient that one of the alternatives is met. Versions are compared as in R, e.g.
## R 4.5.2 does not meet "<= 4.5", but it meets "< 4.6".
##
## @return A named list with the same types of requirements, where each
## constraint is a list with elements `op` and `version`, and named by the
## constraint, e.g.
## `list(R = list(">= 4.1.0" = list(op = ">=", version = <package_version>)))`.
## This is sent to the worker, which might run another version of 'future'.
## Because of this, the format must not change and it must only comprise data
## types that are part of R itself.
parse_worker_requirements <- function(requirements) {
  assert_names <- function(x, what) {
    names <- names(x)
    if (length(x) > 0L && (is.null(names) || anyNA(names) || !all(nzchar(names)) || anyDuplicated(names))) {
      stopf("All %s must be uniquely named", what)
    }
  }

  parse_constraints <- function(x, what) {
    if (!is.character(x) || anyNA(x)) {
      stopf("Version requirements on %s must be character strings: %s", what, mode(x))
    }
    pattern <- "^(<|<=|==|!=|>=|>)[[:space:]]*([0-9]+([.-][0-9]+)+)$"
    ok <- grepl(pattern, x)
    if (!all(ok)) {
      stopf("Invalid version requirements on %s: %s", what, commaq(x[!ok]))
    }
    constraints <- lapply(x, FUN = function(constraint) {
      list(
             op = sub(pattern, "\\1", constraint),
        version = package_version(sub(pattern, "\\2", constraint))
      )
    })
    names(constraints) <- x
    constraints
  }

  stop_if_not(is.list(requirements))
  assert_names(requirements, "requirements")
  unknown <- setdiff(names(requirements), c("R", "packages", "any_of"))
  if (length(unknown) > 0L) {
    stopf("Unknown types of requirements: %s", commaq(unknown))
  }

  res <- list()

  constraints <- requirements[["R"]]
  if (length(constraints) > 0L) {
    res[["R"]] <- parse_constraints(constraints, "R")
  }

  pkgs <- as.list(requirements[["packages"]])
  if (length(pkgs) > 0L) {
    assert_names(pkgs, "package requirements")
    for (pkg in names(pkgs)) {
      pkgs[[pkg]] <- parse_constraints(pkgs[[pkg]], sprintf("package %s", sQuote(pkg)))
    }
    res[["packages"]] <- pkgs
  }

  if ("any_of" %in% names(requirements)) {
    alternatives <- requirements[["any_of"]]
    if (!is.list(alternatives) || length(alternatives) == 0L ||
        !is.null(names(alternatives)) ||
        !all(vapply(alternatives, FUN = is.list, FUN.VALUE = NA))) {
      stop("Requirement 'any_of' must be a non-empty, unnamed list of lists, e.g. any_of = list(list(R = \">= 4.4.0\"), list(packages = c(future = \">= 1.84.0\")))")
    }
    res[["any_of"]] <- lapply(alternatives, FUN = parse_worker_requirements)
  }

  res
}


## Prepends a future expression with a call to assert_worker_requirements()
##
## @param expr An R expression.
##
## @param requirements Passed to parse_worker_requirements().
##
## @param reason Passed to assert_worker_requirements().
##
## @return An R expression. If there are no requirements, `expr` as-is.
##
## This must be done by the future expression. If done by evalFuture(), it
## would not protect against workers with a too old version of 'future',
## because some backends call the evalFuture() function that is installed on
## the worker.
##
## The code for the most recent set of requirements is memoized, because it
## is common to create many futures with the same requirements.
inject_assert_worker_requirements <- local({
  ## WORKAROUND: Workers running future (<= 1.83.0) do not have
  ## assert_worker_requirements(). For those, we use a copy of it that is
  ## part of the future expression. When we can assume that all workers have
  ## it, this can be simplified to:
  ##
  ##   future:::assert_worker_requirements(.(requirements), reason = .(reason))
  ##   .(expr)
  tmpl_expr <- bquote_compile({
    "# future:::inject_assert_worker_requirements(): assert requirements on worker"
    if (base::exists("assert_worker_requirements", mode = "function", envir = base::getNamespace("future"), inherits = FALSE)) {
      future:::assert_worker_requirements(.(requirements), reason = .(reason))
    } else {
      .(fcn)(.(requirements), reason = .(reason))
    }
  })

  ## Memoization
  last_args <- NULL
  last_code <- NULL

  function(expr, requirements, reason = NULL) {
    args <- list(requirements, reason)
    if (!identical(args, last_args)) {
      requirements <- parse_worker_requirements(requirements)
      if (!is.null(reason)) {
        stop_if_not(is.character(reason), length(reason) == 1L, !is.na(reason))
      }

      if (length(requirements) == 0L) {
        code <- NULL
      } else {
        ## The function as an expression, i.e. (function(requirements, ...) { ... })
        ## Note, the parser creates 'function' calls with four elements, where
        ## the last one is the 'srcref'. Without it, rlang (<= 1.3.0) gives
        ## error "bad value" when it records a call stack with this code
        fcn <- call("(", call("function", formals(assert_worker_requirements), body(assert_worker_requirements), NULL))
        code <- as.list(bquote_apply(tmpl_expr))
      }

      last_code <<- code
      last_args <<- args
    }

    ## No requirements?
    if (is.null(last_code)) return(expr)

    ## Append the future expression, which may be NULL
    as.call(c(last_code, list(expr)))
  }
})
