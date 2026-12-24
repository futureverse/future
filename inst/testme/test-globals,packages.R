#' @tags globals packages load attach
#' @tags sequential multisession multicore

library(future)
options(future.debug = FALSE)

message("*** Automatically attaching packages, if attached in parent ...")

## NOTE: 'tools' is loaded by 'future', but not attached
for (strategy in supportedStrategies()) {
  message(sprintf("- Strategy: %s ...", strategy))

  plan(strategy)

  for (attach in c(FALSE, TRUE)) {
    message(sprintf("- Attach 'tools': %s", attach))
    if (attach) {
      library(tools)
    } else if ("package:tools" %in% search()) {
      detach("package:tools")
    }
    message("Attached packages: ", paste(search(), collapse = ", "))

    f <- future({
      ## 'file_ext()' is a global variable that should
      ## only work if 'tools' is attached, which it will
      ## only be if it is attached in the parent R session
      file_ext("abc.txt")
    })

    v <- tryCatch(value(f), error = identity)
    print(v)
    if (attach) {
      stopifnot(identical(v, "txt"))
    } else {
      stopifnot(inherits(v, "error"))
    }
  } ## for (attach in ...)

  message(sprintf("- Strategy: %s ... DONE", strategy))
}
if ("package:tools" %in% search()) detach("package:tools")

message("*** Automatically attaching packages, if attached in parent ... done")


message("*** getGlobalsAndPackages() does not drop unexported objects matching other attached packages ...")

## 'sum' exists in package:base (below package:future on search()), but is NOT
## exported by package:future. An unexported object from namespace:future named
## 'sum' must not be dropped as if it were exported by 'future'.
stopifnot(
  "package:future" %in% search(),
  !exists("sum", envir = as.environment("package:future"), inherits = FALSE),
  exists("sum", envir = as.environment("package:future"), inherits = TRUE)
)
fn <- function(x) x + 1L
environment(fn) <- asNamespace("future")
g <- globals::as.Globals(list(sum = fn))
attr(g, "where") <- list(sum = asNamespace("future"))
gp <- getGlobalsAndPackages(quote(sum(1L)), globals = g)
stopifnot("sum" %in% names(gp[["globals"]]))

message("*** getGlobalsAndPackages() does not drop unexported objects matching other attached packages ... done")


message("*** Globals from packages that are loaded but not attached ...")

## Objects recording that they need package 'splines', which is not attached
loadNamespace("splines")
stopifnot(!"package:splines" %in% search())
objs <- list(
  S3 = structure(list(), class = structure("splines_object", package = "splines")),
  ## Emulate an S7 object (to avoid depending on the S7 package)
  S7 = structure(list(), class = c("splines::MyS7", "S7_object"))
)

for (type in names(objs)) {
  message(sprintf("- %s object", type))
  obj <- objs[[type]]

  ## Use fresh workers, because 'splines' stays loaded on the worker
  plan(multisession, workers = 2L)
  f <- future({
    obj
    c(
      loaded   = "splines" %in% loadedNamespaces(),
      attached = "package:splines" %in% search()
    )
  })
  stopifnot(!"splines" %in% f[["packages"]])
  v <- value(f)
  print(v)
  stopifnot(identical(v, c(loaded = TRUE, attached = FALSE)))
  plan(sequential)
}

## An S4 object, whose S4 methods are only found if package 'stats4' is loaded
fit <- stats4::mle(function(mu = 1) sum((1:4 - mu)^2), method = "BFGS")
stopifnot(isS4(fit), !"package:stats4" %in% search())
truth <- utils::capture.output(show(fit))

plan(multisession, workers = 2L)
f <- future({
  list(
    output   = utils::capture.output(show(fit)),
    attached = "package:stats4" %in% search()
  )
})
stopifnot(!"stats4" %in% f[["packages"]])
v <- value(f)
str(v)
stopifnot(identical(v, list(output = truth, attached = FALSE)))
plan(sequential)

## Packages to be loaded are ignored if they are not installed on the worker
obj <- objs[["S3"]]
f <- future({ obj; 42L }, lazy = TRUE)
data <- future:::getFutureData(f)
stopifnot(identical(data[["core"]][["namespaces"]], "splines"))
data[["core"]][["namespaces"]] <- c("non.existing.package", "splines")
r <- future:::evalFuture(data)
stopifnot(
  inherits(r, "FutureResult"),
  identical(r[["value"]], 42L),
  length(r[["conditions"]]) == 0L
)

## ... and may be missing, e.g. with an older version of 'future' on the parent
data[["core"]][["namespaces"]] <- NULL
r <- future:::evalFuture(data)
stopifnot(inherits(r, "FutureResult"), identical(r[["value"]], 42L))

message("*** Globals from packages that are loaded but not attached ... DONE")
