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
