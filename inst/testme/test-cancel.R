#' @tags cancel
#' @tags detritus-files
#' @tags detritus-connections
#' @tags sequential multisession multicore

library(future)
options(future.debug = FALSE)

strategies <- supportedStrategies()
#strategies <- setdiff(strategies, "sequential")

for (strategy in strategies) {
  message(sprintf("plan('%s') ...", strategy))
  plan(strategy)

  n0 <- nbrOfFreeWorkers()
  message("  Number of free workers: ", n0)

  message("  Create a future")
  f <- future({ Sys.sleep(1.0); 42 })
  stopifnot(
     f[["state"]] == "running" ||
    (f[["state"]] == "finished" && inherits(f, "SequentialFuture"))
  )
  stopifnot(
    !resolved(f) || 
    (resolved(f) && f[["state"]] == "finished")
  )

  message("  Cancel future, which also interrupts the future, if supported")
  f <- cancel(f)
  stopifnot({
     f[["state"]] %in% c("canceled", "interrupted") ||
    (f[["state"]] == "finished" && inherits(f, "SequentialFuture"))
  })
  
  n <- nbrOfFreeWorkers()
  message("  Number of free workers (after cancel + interupt): ", n)
  
  message("  Check if canceled + interrupted future is resolved")
  f <- resolve(f)
  stopifnot(resolved(f))
  stopifnot({
     f[["state"]] %in% c("canceled", "interrupted") ||
    (f[["state"]] == "finished" && inherits(f, "SequentialFuture"))
  })
  
  n <- nbrOfFreeWorkers()
  message("  Number of free workers (after resolve): ", n)
  
  message("  Force collect of canceled future (to free up worker)")
  ## Force collection of the future
  r <- tryCatch(result(f), error = identity)
  n <- nbrOfFreeWorkers()
  message("Number of free workers (after result): ", n)
  stopifnot(n == n0)

  message("  And cancel the same future multiple times")
  for (kk in 1:10) {
    f <- cancel(f)
  }

  message("  Create another canceled future")
  f <- future({ Sys.sleep(0.5); 42 })
  f <- cancel(f)
  v <- tryCatch(value(f), FutureInterruptError = identity)
  stopifnot(is.numeric(v) || inherits(v, "FutureInterruptError"))

  message("  Create yet another future")
  ## Create another future
  f <- future(42)
  v <- value(f)
  n <- nbrOfFreeWorkers()
  message("  Number of free workers (after result): ", n)
  stopifnot(n == n0)

  message(sprintf("plan('%s') .. done", strategy))
}

message("  Containers: list, listenv, environment with %<-% promises")
plan(sequential)

## list-matrix preserves dim/attributes and returns x invisibly
m <- structure(list(future(1L, lazy = TRUE), future(2L, lazy = TRUE)), dim = c(1L, 2L))
res <- withVisible(cancel(m))
stopifnot(
  !res$visible,
  identical(res$value, m),
  identical(dim(res$value), c(1L, 2L)),
  m[[1]]$state == "canceled",
  m[[2]]$state == "canceled"
)

if (requireNamespace("listenv", quietly = TRUE)) {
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
} ## if (requireNamespace("listenv", quietly = TRUE))

## environment with %<-% promises and hidden future cancels without forcing and returns x invisibly
env <- new.env(parent = emptyenv())
env$a %<-% { 1L } %lazy% TRUE
env$.hidden <- future(2L, lazy = TRUE)
env$b <- 3L
fa <- futureOf(a, envir = env)
res <- withVisible(cancel(env))
stopifnot(
  !res$visible,
  identical(res$value, env),
  fa$state == "canceled",
  inherits(tryCatch(env$a, error = identity), "FutureCanceledError"),
  env$.hidden$state == "canceled",
  identical(env$b, 3L)
)

message("Shut down future backend")
plan(sequential)
gc()
