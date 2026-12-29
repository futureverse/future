#' @tags rng seed
#' @tags sequential cluster

library(future)

message("*** future(..., seed = <seed>) with non-default 'normal.kind' ...")

okind <- RNGkind()
oseed <- globalenv()[[".Random.seed"]]

normal_kinds <- c("Inversion", "Kinderman-Ramage", "Ahrens-Dieter", "Box-Muller")

values <- list()
for (strategy in c("sequential", "cluster")) {
  message(sprintf("- plan('%s') ...", strategy))
  if (strategy == "sequential") {
    plan(sequential)
  } else {
    plan(cluster, workers = 1L)
  }

  for (kind in c("Mersenne-Twister", "L'Ecuyer-CMRG")) {
    for (normal_kind in normal_kinds) {
      name <- paste(kind, normal_kind, sep = " + ")
      message("  - ", name)
      RNGkind(kind, normal.kind = normal_kind)
      main <- RNGkind()

      ## The future uses the same method for normal numbers
      set.seed(42)
      f <- future(list(kinds = RNGkind(), x = rnorm(3)), seed = TRUE)
      v <- value(f)
      stopifnot(identical(v[["kinds"]], c("L'Ecuyer-CMRG", main[-1])))

      ## Reproducible
      set.seed(42)
      f <- future(rnorm(3), seed = TRUE)
      stopifnot(identical(value(f), v[["x"]]))

      ## Fixed seed
      x1 <- value(future(rnorm(3), seed = 42L))
      x2 <- value(future(rnorm(3), seed = 42L))
      stopifnot(identical(x1, x2))

      ## The main R session is not affected
      stopifnot(identical(RNGkind(), main))

      ## Same results regardless of backend
      res <- list(v, x1)
      if (is.null(values[[name]])) values[[name]] <- res
      stopifnot(identical(res, values[[name]]))
    }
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

message("*** future(..., seed = <seed>) with non-default 'normal.kind' ... DONE")
