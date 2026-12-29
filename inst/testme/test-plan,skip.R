#' @tags plan
#' @tags sequential multisession

library(future)

options(future.debug = FALSE)

message("*** plan(..., .skip = ...) ...")

## A FutureBackend is an environment, so identical() tells whether
## it is the same backend instance or a new one. Note, we cannot use
## the backend 'uuid', because it is derived from proc.time(), which
## may be the same for two backends created in quick succession on
## MS Windows
same_backend <- function(backend) identical(plan("backend"), backend)

strategies <- list(sequential = list(sequential))
if (parallelly::availableCores() >= 2L) {
  strategies[["multisession"]] <- list(multisession, workers = 2L)
}

for (name in names(strategies)) {
  args <- strategies[[name]]
  set_plan <- function(...) do.call(plan, args = c(args, list(...)))
  message(sprintf("- plan('%s')", name))

  set_plan()
  backend0 <- plan("backend")

  message("  - default: setting the same plan again is skipped")
  set_plan()
  stopifnot(same_backend(backend0))

  message("  - .skip = TRUE: setting the same plan again is skipped")
  set_plan(.skip = TRUE)
  stopifnot(same_backend(backend0))

  message("  - .skip = FALSE: setting the same plan again replaces it")
  set_plan(.skip = FALSE)
  backend1 <- plan("backend")
  stopifnot(!same_backend(backend0))

  ## The new backend works
  f <- future(42L)
  stopifnot(identical(value(f), 42L))

  message("  - .skip = TRUE: setting a different plan is not skipped")
  set_plan(gc = TRUE, .skip = TRUE)
  stopifnot(!same_backend(backend1))
}

message("- plan(<saved plan>, .skip = ...)")
get_pid <- function() value(future(Sys.getpid()))
plan(cluster, workers = 1L)
oplan <- plan("list")
pid <- get_pid()

plan(oplan)
stopifnot(get_pid() == pid)

plan(oplan, .skip = TRUE)
stopifnot(get_pid() == pid)

## The worker is restarted
plan(oplan, .skip = FALSE)
stopifnot(get_pid() != pid)

plan(sequential)

message("*** all.equal() for future strategies - no namespace recursion ...")
## Regression test: comparing two strategies with the same formals() and
## attribute names (e.g. 'class', 'factory', 'tweakable') must not recurse
## into 'factory' function environments via base::all.equal.environment(),
## which triggers a node stack overflow in R 4.1.0-4.5.3 when an environment
## pairs a function against NULL.
env1 <- new.env(parent = emptyenv())
for (nm in letters[1:10]) {
  env1[[nm]] <- function() 1L
  environment(env1[[nm]]) <- env1
}
env2 <- new.env(parent = emptyenv())
env2$a <- NULL

factory1 <- function(...) NULL
environment(factory1) <- env1
factory2 <- function(...) NULL
environment(factory2) <- env2

s1 <- function(..., envir = parent.frame()) NULL
class(s1) <- c("dummy_a", "future", "function")
attr(s1, "init") <- TRUE
attr(s1, "factory") <- factory1
attr(s1, "tweakable") <- c("gc")

s2 <- function(..., envir = parent.frame()) NULL
class(s2) <- c("dummy_b", "future", "function")
attr(s2, "init") <- TRUE
attr(s2, "factory") <- factory2
attr(s2, "tweakable") <- c("gc")

## Different classes -> returns early
res <- all.equal(s1, s2)
stopifnot(identical(res, "Classes differ"))

## Same class, same factory body, different factory environments -> still differs
## without recursing into all.equal.environment()
class(s2) <- class(s1)
res <- all.equal(s1, s2)
stopifnot(identical(res, "Attribute values differ"))

## Same strategy -> equal
stopifnot(isTRUE(all.equal(s1, s1)))

message("*** plan(..., .skip = ...) ... DONE")
