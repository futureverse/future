#' @tags nbrOfFreeWorkers
#' @tags multicore

library(future)

if (supportsMulticore()) {
message("*** nbrOfFreeWorkers() - more forked processes than workers ...")

mcparallel <- parallel::mcparallel
mccollect <- parallel::mccollect

plan(multicore, workers = 2L)
stopifnot(nbrOfFreeWorkers() == 2L)

## Keep all forked processes running until told otherwise
done_file <- tempfile("done-")
wait <- function() {
  t_max <- Sys.time() + 60
  while (!file.exists(done_file) && Sys.time() < t_max) Sys.sleep(0.1)
  42L
}

f <- future(wait())
stopifnot(nbrOfFreeWorkers() == 1L)

## Forked processes that are not futures also occupy cores
jobs <- lapply(1:3, FUN = function(ii) mcparallel(wait()))
n <- nbrOfFreeWorkers()
print(n)
stopifnot(length(n) == 1L, n == 0L)

out <- capture.output(print(plan("backend")))
print(out)
stopifnot("Number of free workers: 0" %in% out)

file.create(done_file)
stopifnot(all(unlist(mccollect(jobs)) == 42L))
stopifnot(value(f) == 42L)
stopifnot(nbrOfFreeWorkers() == 2L)
file.remove(done_file)

plan(sequential)

message("*** nbrOfFreeWorkers() - more forked processes than workers ... DONE")
} ## if (supportsMulticore())
