#' @tags sequential cluster

library(future)

assert_worker_requirements <- future:::assert_worker_requirements
parse_worker_requirements <- future:::parse_worker_requirements
inject_assert_worker_requirements <- future:::inject_assert_worker_requirements

met <- list(
  list(),
  list(R = ">= 3.2.0"),
  list(R = c(">= 3.2.0", "< 99.0.0", "!= 98.0.0")),
  list(R = sprintf("== %s", getRversion())),
  list(packages = c(future = ">= 1.0.0")),
  list(packages = list(future = c("> 1.0.0", "<= 99.0.0"), stats = character(0L))),
  list(R = ">=3.2.0", packages = c(future = ">=1.0.0-9000")),
  ## Alternatives
  list(any_of = list(list(R = ">= 3.2.0"))),
  list(any_of = list(list(R = ">= 3.2.0"), list(R = ">= 99.0.0"))),
  list(any_of = list(list(R = ">= 99.0.0"), list(R = ">= 3.2.0"))),
  list(R = ">= 3.2.0", any_of = list(list(packages = list(non.existing.pkg = character(0L))), list(packages = list(stats = character(0L))))),
  ## (A or B) and (C or D)
  list(any_of = list(
    list(R = ">= 99.0.0"),
    list(R = ">= 3.2.0", any_of = list(list(R = ">= 99.0.0"), list(packages = c(future = ">= 1.0.0"))))
  ))
)

unmet <- list(
  "R (>= 99.0.0) is required" = list(R = ">= 99.0.0"),
  "R (< 3.0.0, != " = list(R = c(">= 3.0.0", "< 3.0.0", sprintf("!= %s", getRversion()))),
  "package 'future' (>= 99.0.0) is required" = list(packages = c(future = ">= 99.0.0")),
  "package 'non.existing.pkg' is required, but it is not installed" = list(packages = list(non.existing.pkg = character(0L))),
  ## All of them are reported
  "R (>= 99.0.0) is required, but it runs R " = list(R = ">= 99.0.0", packages = c(future = "< 1.0.0")),
  "package 'future' (< 1.0.0) is required" = list(R = ">= 99.0.0", packages = c(future = "< 1.0.0")),
  ## Alternatives
  "at least one of 1 alternatives is required, but none is met: [1] R (>= 99.0.0)" = list(any_of = list(list(R = ">= 99.0.0"))),
  ", [2] package 'non.existing.pkg' is required" = list(any_of = list(list(R = ">= 99.0.0"), list(packages = list(non.existing.pkg = character(0L))))),
  ## All requirements of an alternative must be met
  " and package 'future' (< 1.0.0) is required" = list(any_of = list(list(R = c(">= 3.2.0", "< 3.0.0"), packages = c(future = "< 1.0.0")))),
  ## Other requirements must be met too
  "requirements: R (>= 98.0.0) is required" = list(R = ">= 98.0.0", any_of = list(list(R = ">= 3.2.0"))),
  "requirements: at least one of 2 alternatives" = list(R = ">= 3.2.0", any_of = list(list(R = ">= 99.0.0"), list(R = "< 3.0.0"))),
  ## Nested alternatives
  "[1] at least one of 2 alternatives" = list(any_of = list(list(R = ">= 3.2.0", any_of = list(list(R = ">= 99.0.0"), list(R = "< 3.0.0")))))
)

assert_unmet <- function(res, pattern) {
  stopifnot(
    inherits(res, "FutureLaunchError"),
    inherits(res, "FutureError"),
    grepl(pattern, conditionMessage(res), fixed = TRUE)
  )
}


message("*** assert_worker_requirements() ...")

for (requirements in met) {
  assert_worker_requirements(parse_worker_requirements(requirements))
}

for (pattern in names(unmet)) {
  res <- tryCatch(assert_worker_requirements(parse_worker_requirements(unmet[[pattern]])), error = identity)
  print(res)
  assert_unmet(res, pattern)
}

message("- reason")
res <- tryCatch(assert_worker_requirements(parse_worker_requirements(list(R = ">= 99.0.0")), reason = "100% needed"), error = identity)
assert_unmet(res, "Reason for requirements: 100% needed")

message("- unknown types of requirements are not ignored")
res <- tryCatch(assert_worker_requirements(list(unknown = 42)), error = identity)
print(res)
assert_unmet(res, "requirement of type 'unknown' is not supported")

message("- unknown types of requirements in alternatives")
alternatives <- list(list(unknown = 42), parse_worker_requirements(list(R = ">= 3.2.0")))
assert_worker_requirements(list(any_of = alternatives))
res <- tryCatch(assert_worker_requirements(list(any_of = alternatives[1])), error = identity)
print(res)
assert_unmet(res, "requirement of type 'unknown' is not supported")

## Because it is also injected into future expressions evaluated by workers
## with older versions of 'future', it must only call functions in packages
## that come with R, and must do so using <pkg>::<name>()
pkgs <- character(0L)
walk <- function(expr) {
  if (!is.call(expr)) return()
  if (identical(expr[[1]], as.name("::"))) {
    pkgs <<- c(pkgs, as.character(expr[[2]]))
    return()
  }
  for (kk in seq_along(expr)) if (!identical(expr[[kk]], quote(expr = ))) walk(expr[[kk]])
}
walk(body(assert_worker_requirements))
print(table(pkgs))
stopifnot(all(pkgs %in% c("base", "utils")))
globals <- codetools::findGlobals(assert_worker_requirements, merge = FALSE)
print(globals)
stopifnot(
  length(globals[["variables"]]) == 0L,
  !any(grepl("^[[:alpha:]]", setdiff(globals[["functions"]], c("for", "function", "if", "next"))))
)

message("*** assert_worker_requirements() ... DONE")


message("*** parse_worker_requirements() ...")

## The format must not change, because it is sent to workers, which might
## run another version of 'future'
res <- parse_worker_requirements(list(
  R = c(">= 4.2", "<4.6"),
  packages = list(future = ">= 1.83.0-9000", stats = character(0L))
))
str(res)
truth <- list(
  R = list(
    ">= 4.2" = list(op = ">=", version = package_version("4.2")),
    "<4.6"   = list(op = "<", version = package_version("4.6"))
  ),
  packages = list(
    future = list(
      ">= 1.83.0-9000" = list(op = ">=", version = package_version("1.83.0-9000"))
    ),
    stats = list()
  )
)
stopifnot(all.equal(res, truth, check.attributes = FALSE),
          identical(names(res[["R"]]), names(truth[["R"]])),
          identical(res[["R"]][[1]], truth[["R"]][[1]]),
          identical(names(res[["packages"]]), names(truth[["packages"]])),
          length(res[["packages"]][["stats"]]) == 0L)

## Alternatives are parsed the same way
a <- list(R = ">= 4.2")
b <- list(packages = list(stats = character(0L)))
res <- parse_worker_requirements(c(a, list(any_of = list(a, b))))
stopifnot(identical(res, c(
  parse_worker_requirements(a),
  list(any_of = list(parse_worker_requirements(a), parse_worker_requirements(b)))
)))

## No requirements
for (requirements in list(list(), list(R = character(0L)), list(packages = list()))) {
  stopifnot(length(parse_worker_requirements(requirements)) == 0L)
}

invalid <- list(
  c(R = ">= 4.1.0"),
  list(">= 4.1.0"),
  list(R = ">= 4.1.0", R = "< 5.0.0"),
  list(R = "4.1.0"),
  list(R = "=> 4.1.0"),
  list(R = ">= abc"),
  list(R = NA_character_),
  list(R = 4.1),
  list(packages = ">= 1.0.0"),
  list(packages = c(future = "1.0.0")),
  list(unknown = 42),
  list(any_of = list()),
  list(any_of = ">= 4.1.0"),
  list(any_of = list(R = ">= 4.1.0")),
  list(any_of = list(a = list(R = ">= 4.1.0"))),
  list(any_of = list(list(R = ">= 4.1.0"), ">= 4.1.0")),
  list(any_of = list(list(R = ">= 4.1.0"), list(R = "4.1.0"))),
  list(any_of = list(list(any_of = list())))
)
for (requirements in invalid) {
  res <- tryCatch(parse_worker_requirements(requirements), error = identity)
  stopifnot(inherits(res, "error"))
}

message("*** parse_worker_requirements() ... DONE")


message("*** inject_assert_worker_requirements() ...")

message("- No requirements")
stopifnot(identical(inject_assert_worker_requirements(quote(42), list()), quote(42)))

message("- Memoization")
a <- list(R = ">= 3.2.0")
b <- list(R = ">= 3.2.0", packages = c(future = ">= 1.0.0"))
exprs <- list(quote(42), NULL, quote(x), quote({ 1; 2 }))
truth <- lapply(exprs, FUN = inject_assert_worker_requirements, a)
for (kk in seq_along(exprs)) {
  code <- inject_assert_worker_requirements(exprs[[kk]], a)
  stopifnot(
    identical(code, truth[[kk]]),
    length(code) == 4L,
    identical(code[[4]], exprs[[kk]]),
    ## Other requirements, or another reason, must not use memoized results
    !identical(inject_assert_worker_requirements(exprs[[kk]], b), code),
    !identical(inject_assert_worker_requirements(exprs[[kk]], a, reason = "testing"), code),
    identical(inject_assert_worker_requirements(exprs[[kk]], list()), exprs[[kk]])
  )
}
## Invalid requirements are not memoized
for (kk in 1:2) {
  res <- tryCatch(inject_assert_worker_requirements(quote(42), list(R = "4.1.0")), error = identity)
  stopifnot(inherits(res, "error"))
}

message("- Same type of code as created by the R parser")
expr <- inject_assert_worker_requirements(quote(42), list(R = ">= 3.2.0"))
fcn <- expr[[3]][[4]][[2]][[1]][[2]]
print(fcn[1:2])
stopifnot(
  identical(fcn[[1]], as.name("function")),
  length(fcn) == length(quote(function(x) x))
)
if (requireNamespace("rlang", quietly = TRUE)) {
  expr <- inject_assert_worker_requirements(quote(rlang::abort("boom")), list(R = ">= 3.2.0"))
  ## As when evaluated by a future, the code must be part of the call stack
  res <- tryCatch(eval(bquote(identity(.(expr)))), error = identity)
  print(conditionMessage(res))
  stopifnot(inherits(res, "rlang_error"), identical(conditionMessage(res), "boom"))
}

message("- Visibility is preserved")
expr <- inject_assert_worker_requirements(quote(invisible(42)), list(R = ">= 3.2.0"))
print(expr)
stopifnot(identical(withVisible(eval(expr)), list(value = 42, visible = FALSE)))

message("- Workers without assert_worker_requirements()")
fallback <- function(...) {
  expr <- inject_assert_worker_requirements(quote(42), ...)
  ## Pretend that the worker does not have assert_worker_requirements()
  stopifnot(identical(expr[[3]][[2]][[2]], "assert_worker_requirements"))
  expr[[3]][[2]][[2]] <- "non-existing-function"
  eval(expr, envir = new.env(parent = globalenv()))
}
for (requirements in met[-1]) {
  stopifnot(identical(fallback(requirements), 42))
}
for (requirements in unmet) {
  res <- tryCatch(fallback(requirements, reason = "100% needed"), error = identity)
  truth <- tryCatch(assert_worker_requirements(parse_worker_requirements(requirements), reason = "100% needed"), error = identity)
  stopifnot(inherits(res, "FutureLaunchError"), identical(res, truth))
}

for (strategy in c("sequential", "cluster")) {
  message("- plan: ", strategy)
  if (strategy == "sequential") {
    plan(sequential)
  } else {
    plan(cluster, workers = 1L)
  }

  ## Globals and errors are unaffected
  a <- 2
  requirements <- list(R = ">= 3.2.0", packages = c(future = ">= 1.0.0"))
  expr <- inject_assert_worker_requirements(quote(21 * a), requirements)
  stopifnot(identical(value(future(expr, substitute = FALSE)), 42))
  expr <- inject_assert_worker_requirements(quote(stop("boom")), requirements)
  res <- tryCatch(value(future(expr, substitute = FALSE)), error = identity)
  stopifnot(identical(class(res), c("simpleError", "error", "condition")))

  ## Unmet requirements. The expression must not be evaluated
  file <- tempfile()
  for (pattern in names(unmet)) {
    expr <- inject_assert_worker_requirements(bquote(file.create(.(file))), unmet[[pattern]])
    res <- tryCatch(value(future(expr, substitute = FALSE)), error = identity)
    assert_unmet(res, pattern)
    stopifnot(!file.exists(file))
  }

  ## Packages are asserted before they are attached
  f <- future({ a + 1 }, packages = c("tools", "utils", "tools"))
  stopifnot(identical(value(f), 3))
  f <- future(file.create(file), packages = c("tools", "non.existing.pkgA", "non.existing.pkgB"), lazy = TRUE)
  res <- tryCatch(value(f), error = identity)
  print(res)
  assert_unmet(res, "package 'non.existing.pkgA' is required, but it is not installed; package 'non.existing.pkgB' is required")
  stopifnot(!grepl("'tools'", conditionMessage(res)), !file.exists(file))

  ## The error is signaled by value(), not by future(), regardless of backend
  for (lazy in c(FALSE, TRUE)) {
    f <- future(42, packages = "non.existing.pkg", lazy = lazy)
    stopifnot(inherits(f, "Future"), is.logical(resolved(f)))
    for (kk in 1:2) {
      res <- tryCatch(value(f), error = identity)
      stopifnot(
        identical(class(res)[1], "FutureLaunchError"),
        grepl("^The future was not evaluated, because the R process ", conditionMessage(res))
      )
    }
  }

  ## The error specifies which future failed
  for (label in list(NULL, "my-label")) {
    f <- future(42, packages = "non.existing.pkg", label = label, lazy = TRUE)
    res <- tryCatch(value(f), error = identity)
    print(res)
    stopifnot(
      identical(class(res)[1], "FutureLaunchError"),
      identical(attr(res, "uuid"), f[["uuid"]]),
      identical(attr(res, "label"), label),
      length(gregexpr("[future ", conditionMessage(res), fixed = TRUE)[[1]]) == 1L,
      is.null(label) || grepl(paste("[future", sQuote(label)), conditionMessage(res), fixed = TRUE)
    )
  }

  ## The worker is still functional
  stopifnot(identical(value(future(42)), 42))
}

plan(sequential)

message("*** inject_assert_worker_requirements() ... DONE")
