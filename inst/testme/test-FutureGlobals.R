#' @tags FutureGlobals

library(future)

message("*** FutureGlobals() ...")

fg1 <- FutureGlobals()
print(fg1)
stopifnot(
  inherits(fg1, "FutureGlobals"),
  identical(attr(class(fg1), "package", exact = TRUE)[1], "future")
)

fg2 <- FutureGlobals(fg1)
print(fg2)
stopifnot(identical(attr(class(fg2), "package", exact = TRUE), attr(class(fg1), "package", exact = TRUE)))

g <- globals::as.Globals(list(a = 1, b = 1:3))
print(g)

fg3 <- FutureGlobals(g)
print(fg3)
expected_pkgs <- unique(c("future", attr(class(g), "package", exact = TRUE)))
stopifnot(identical(attr(class(fg3), "package", exact = TRUE), expected_pkgs))

fg4 <- as.FutureGlobals(g)
print(fg4)
stopifnot(identical(attr(class(fg4), "package", exact = TRUE), expected_pkgs))

print(resolved(fg3))

fg <- fg4

fg_unique <- unique(fg)
print(fg_unique)

fg_resolved <- resolve(fg)
print(fg_resolved)

message("- FutureGlobals() - exceptions ...")

res <- tryCatch(g <- FutureGlobals(NULL), error = identity)
print(res)
stopifnot(inherits(res, "error"))

message("*** FutureGlobals() ... DONE")

