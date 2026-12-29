#' @tags rng reset
#' @tags sequential cluster

library(future)

message("*** RNG kinds are reset after a future has been evaluated ...")

okind <- RNGkind()
oseed <- globalenv()[[".Random.seed"]]

## Argument 'sample.kind' was introduced in R 3.6.0
kinds <- list(kind = "Wichmann-Hill", normal.kind = "Box-Muller")
if (getRversion() >= "3.6.0") kinds[["sample.kind"]] <- "Rounding"
## Argument 'binom.kind' was introduced in R-devel (to become R 4.7.0)
if ("binom.kind" %in% names(formals(RNGkind))) kinds[["binom.kind"]] <- "Buggy BTPE"

for (strategy in c("sequential", "cluster")) {
  message(sprintf("- plan('%s') ...", strategy))
  if (strategy == "sequential") {
    plan(sequential)
  } else {
    plan(cluster, workers = 1L)
  }

  for (seeded in c(FALSE, TRUE)) {
    message("  - existing random seed: ", seeded)
    if (seeded) {
      set.seed(42)
    } else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
      rm(list = ".Random.seed", envir = globalenv(), inherits = FALSE)
    }
    seed <- globalenv()[[".Random.seed"]]
    main <- RNGkind()
    worker <- value(future(RNGkind(), seed = NULL))

    f <- future({
      suppressWarnings(do.call(RNGkind, args = kinds))
      RNGkind()
    }, seed = NULL)
    res <- value(f)
    print(res)
    stopifnot(identical(res, unlist(kinds, use.names = FALSE)))

    ## The main R session and the next future are not affected
    stopifnot(
      identical(RNGkind(), main),
      identical(globalenv()[[".Random.seed"]], seed),
      identical(value(future(RNGkind(), seed = NULL)), worker)
    )
  }

  plan(sequential)
  message(sprintf("- plan('%s') ... done", strategy))
}

## Undo
suppressWarnings(do.call(RNGkind, args = as.list(okind)))
if (is.null(oseed)) {
  rm(list = ".Random.seed", envir = globalenv(), inherits = FALSE)
} else {
  assign(".Random.seed", oseed, envir = globalenv(), inherits = FALSE)
}

message("*** RNG kinds are reset after a future has been evaluated ... DONE")
