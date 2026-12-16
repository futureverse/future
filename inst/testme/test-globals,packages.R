#' @tags globals packages load attach
#' @tags sequential multisession multicore

library(future)
options(future.debug = FALSE)

message("*** Automatically attaching packages, if attached in parent ...")

if (requireNamespace("listenv", quietly = TRUE)) {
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
  
    message(sprintf("- Strategy: %s ... DONE", strategy))
  }
} ## if (requireNamespace("listenv", quietly = TRUE))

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
