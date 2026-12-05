import_from <- function(name, mode = "function", default = NULL, package) {
  ns <- getNamespace(package)
  if (exists(name, mode = mode, envir = ns, inherits = FALSE)) {
    get(name, mode = mode, envir = ns, inherits = FALSE)
  } else if (!is.null(default)) {
    default
  } else {
    stop(sprintf("No such '%s' %s: %s()", package, mode, name))
  }
}

import_parallelly <- function(...) {
  import_from(..., package = "parallelly")
}

import_parallel <- function(...) {
  import_from(..., package = "parallel")
}

import_parallel_fcn <- function(name, ...) {
  import_from(name, ..., default = function(...) {
    stop(sprintf("No such function: parallel:::%s()", name))
  }, package = "parallel")
}

## We are currently importing the following non-exported functions:
## * cluster futures:
##   - parallel:::defaultCluster()  ## non-critical / not really needed /
##                                  ## can be dropped in R (>= 3.5.0)
##   - parallel:::closeNode()       ## non-critical / 
##                                  ## can be dropped in R (>= 4.4.0)
##   - parallel:::sendCall()        ## run()
##   - parallel:::recvData()        ## can be dropped in R (>= 4.4.0)
## * multicore futures:
##   - parallel:::selectChildren()  ## resolved()
##   - parallel:::rmChild()         ## value()
## As well as the following ones (because they are not exported on Windows):
## * multicore futures:
##   - parallel::mcparallel()       ## run()
##   - parallel::mccollect()        ## value()
importParallel <- import_parallelly("importParallel")
stealth_sample.int <- import_parallelly("stealth_sample.int", default = function(n, size = n, replace = FALSE, ...) {
  ## Nothing to do?
  if (size == 0L) return(integer(0L))

  ## Nothing to randomize?
  if (n == 1L) {
    if (!replace && size > 1L) {
      stopf("Cannot take a sample (n = %d) larger than the population (m = %d) when 'replace = FALSE'", size, n)
    }
    return(rep(1L, times = size))
  }

  oseed <- .GlobalEnv[[".Random.seed"]]
  on.exit({
    if (is.null(oseed)) {
      rm(list = ".Random.seed", envir = .GlobalEnv, inherits = FALSE)
    } else {
      .GlobalEnv[[".Random.seed"]] <- oseed
    }
  })

  ## Generate a pseudo-random seed based on the current random
  ## state, current time, and the process ID
  time_offset <- format(Sys.time(), format = "%H%M%OS6") ## current time
  time_offset <- sub(".", "", time_offset, fixed = TRUE)
  time_offset <- strsplit(time_offset, split = "", fixed = TRUE)[[1]]
  time_offset <- sample(time_offset)  ## current RNG state
  time_offset <- paste(time_offset, collapse = "")
  time_offset <- as.numeric(time_offset)
  time_offset <- time_offset + Sys.getpid() ## process ID
  time_offset <- time_offset %% .Machine[["integer.max"]]
  set.seed(time_offset)

  sample.int(n = n, size = size, replace = replace, ...)
})
