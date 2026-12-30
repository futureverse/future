#' @tags rng seed
#' @tags sequential cluster

library(future)

message("*** future(..., seed = <seed>) with non-default 'normal.kind' ...")

okind <- RNGkind()
oseed <- globalenv()[[".Random.seed"]]

normal_kinds <- c("Inversion", "Kinderman-Ramage", "Ahrens-Dieter")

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

message("- Box-Muller is not supported ...")

make_rng_seeds <- future:::make_rng_seeds

assert_not_supported <- function(expr) {
  oseed <- globalenv()[[".Random.seed"]]
  res <- tryCatch(expr, error = identity)
  print(res)
  stopifnot(
    inherits(res, "error"),
    grepl("does not support RNGkind(normal.kind = \"Box-Muller\")", conditionMessage(res), fixed = TRUE),
    ## The RNG state is not affected
    identical(globalenv()[[".Random.seed"]], oseed),
    identical(RNGkind()[2], normal_kind)
  )
}

for (kind in c("Mersenne-Twister", "L'Ecuyer-CMRG")) {
  RNGkind(kind, normal.kind = "Box-Muller")
  normal_kind <- "Box-Muller"
  set.seed(42)
  for (seed in list(TRUE, 42L)) {
    assert_not_supported(future(rnorm(1), seed = seed))
    assert_not_supported(future(rnorm(1), seed = seed, lazy = TRUE))
    assert_not_supported(make_rng_seeds(2L, seed = seed))
  }

  ## Also when there is no random seed
  rm(list = ".Random.seed", envir = globalenv(), inherits = FALSE)
  assert_not_supported(future(rnorm(1), seed = TRUE))

  ## Futures that do not use parallel random number generation still work
  stopifnot(
    identical(value(future(42)), 42),
    identical(value(future(42, seed = NULL)), 42),
    is.null(make_rng_seeds(2L, seed = FALSE)),
    is.null(make_rng_seeds(2L, seed = NULL))
  )
}

## Box-Muller seeds are not supported, regardless of the current RNG kind
RNGkind("L'Ecuyer-CMRG", normal.kind = "Box-Muller")
set.seed(42)
bm_seed <- globalenv()[[".Random.seed"]]
RNGkind("L'Ecuyer-CMRG", normal.kind = "Inversion")
set.seed(42)
ok_seed <- globalenv()[[".Random.seed"]]
normal_kind <- "Inversion"
assert_not_supported(future(rnorm(1), seed = bm_seed))
assert_not_supported(make_rng_seeds(2L, seed = bm_seed))
assert_not_supported(make_rng_seeds(2L, seed = list(bm_seed, bm_seed)))
assert_not_supported(make_rng_seeds(2L, seed = list(ok_seed, bm_seed)))

## ... whereas other seeds are, also when the current RNG kind is Box-Muller
RNGkind(normal.kind = "Box-Muller")
v <- value(future(rnorm(1), seed = ok_seed))
stopifnot(
  is.numeric(v),
  identical(make_rng_seeds(1L, seed = list(ok_seed)), list(ok_seed)),
  length(make_rng_seeds(2L, seed = ok_seed)) == 2L
)

message("- Box-Muller is not supported ... done")


## Undo
suppressWarnings(do.call(RNGkind, args = as.list(okind)))
if (is.null(oseed)) {
  rm(list = ".Random.seed", envir = globalenv(), inherits = FALSE)
} else {
  assign(".Random.seed", oseed, envir = globalenv(), inherits = FALSE)
}

message("*** future(..., seed = <seed>) with non-default 'normal.kind' ... DONE")
