#' @tags resolved cancel
#' @tags lazy
#' @tags sequential

library(future)

message("*** resolved() - lazy, sequential futures with errors ...")

plan(sequential)

message("- lazy future that has not been launched")
f <- future(42L, lazy = TRUE)
stopifnot(resolved(f), identical(value(f), 42L), resolved(f))

message("- lazy future that produces a run-time error")
f <- future(stop("boom"), lazy = TRUE)
stopifnot(resolved(f))
res <- tryCatch(value(f), error = identity)
stopifnot(identical(conditionMessage(res), "boom"), resolved(f))

message("- lazy future that is canceled after being resolved")
f <- future(42L, lazy = TRUE)
stopifnot(identical(value(f), 42L))
f <- cancel(f)
stopifnot(resolved(f))
res <- tryCatch(value(f), error = identity)
print(res)
stopifnot(inherits(res, "FutureCanceledError"), resolved(f))

message("- lazy future that failed to launch")
f <- future(42L, lazy = TRUE, packages = "non-existing-package")
res <- tryCatch(value(f), error = identity)
print(res)
stopifnot(inherits(res, "FutureLaunchError"), resolved(f))
res <- tryCatch(value(f), error = identity)
stopifnot(inherits(res, "FutureLaunchError"))

message("- list of futures")
fs <- list(future(1L, lazy = TRUE), f, future(3L))
stopifnot(identical(resolved(fs), c(TRUE, TRUE, TRUE)))

message("*** resolved() - lazy, sequential futures with errors ... DONE")
