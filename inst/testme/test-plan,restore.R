#' @tags plan
#' @tags cluster multisession

library(future)

message("*** Workers are shut down also after restoring a saved plan ...")

n_connections <- function() {
  sum(showConnections()[, "class"] == "sockconn")
}
n0 <- n_connections()

nworkers <- 2L

## Send one future to each worker
get_pids <- function() {
  fs <- lapply(seq_len(nbrOfWorkers()), FUN = function(ii) future(Sys.getpid()))
  unlist(value(fs))
}

changes <- list(
  "plan(sequential); plan(<list>)" = function(oplan) {
    plan(sequential)
    plan(oplan)
  },
  "plan(sequential); plan(<function>)" = function(oplan) {
    strategy <- oplan[[1]]
    plan(sequential)
    plan(strategy)
  },
  "plan(<list>, .skip = FALSE)" = function(oplan) {
    plan(oplan, .skip = FALSE)
  }
)

for (strategy in c("cluster", "multisession")) {
  for (name in names(changes)) {
    message(sprintf("- %s: %s", strategy, name))
    plan(strategy, workers = nworkers)
    oplan <- plan("list")
    pids <- get_pids()

    for (kk in 1:2) {
      changes[[name]](oplan)
      stopifnot(
        inherits(plan("next"), strategy),
        nbrOfWorkers() == nworkers,
        nbrOfFreeWorkers() == nworkers
      )
      ## The workers were restarted
      pids2 <- get_pids()
      stopifnot(length(intersect(pids2, pids)) == 0L)
      pids <- pids2
      stopifnot(n_connections() == n0 + nworkers)
    }

    ## All workers are shut down
    plan(sequential)
    stopifnot(n_connections() == n0)
  }
}

message("- cluster created by the user")
cl <- parallelly::makeClusterPSOCK(1L)
plan(cluster, workers = cl)
oplan <- plan("list")
pid <- get_pids()
plan(sequential)
plan(oplan)
stopifnot(identical(get_pids(), pid))
plan(sequential)
## It is up to the user to stop it
stopifnot(n_connections() == n0 + 1L)
parallel::stopCluster(cl)
stopifnot(n_connections() == n0)

message("*** Workers are shut down also after restoring a saved plan ... DONE")
