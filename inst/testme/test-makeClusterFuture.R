if (getRversion() >= "4.4.0") {
  library(future)
  library(parallel)

  a <- 42

  FUN <- function(x) {
    message("Process ID: ", Sys.getpid())
    list(a = a, mean = mean(rnorm(n = x)))
  }
  
  message("makeCluster():")
  plan(multisession)
  cl <- makeCluster(2)
  set.seed(42)
  clusterSetRNGStream(cl)
  clusterExport(cl, "a")
  y <- list()
  for (kk in 1:3) y[[kk]] <- parLapply(cl, 11:13, FUN)
  str(y)
  stopCluster(cl)
  y_truth <- y
  
  message("makeClusterFuture():")
  plan(multisession, workers = 2)
  cl <- makeClusterFuture()
  set.seed(42)
  clusterSetRNGStream(cl)
  clusterExport(cl, "a")
  y <- list()
  for (kk in 1:3) y[[kk]] <- parLapply(cl, 11:13, FUN)
  str(y)
  plan(sequential)
  
  stopifnot(identical(y, y_truth))

  ## Regression test: top-level clusterCall()/sendCall() must not underflow calls[[0L]]
  top_calls <- list(
    quote(clusterCall(cl, identity, 1L)),
    quote(sendCall(cl[[1]], identity, list(1L))),
    quote(postNode(con, "EXEC", list())),
    quote(sendData(con, list())),
    quote(sendData.FutureNode(con, list())),
    quote(called_via_clusterExport())
  )
  stopifnot(
    identical(future:::called_via_clusterExport(top_calls), FALSE),
    identical(future:::called_via_clusterEvalQ(top_calls), FALSE),
    identical(future:::called_via_clusterSetRNGStream(top_calls[-1]), FALSE)
  )
}
