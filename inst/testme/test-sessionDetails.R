#' @tags sessionDetails

library(future)

sd <- sessionDetails()
stopifnot(identical(attr(class(sd), "package", exact = TRUE), "future"))
print(sd)
print(sd, output = "message")

rm(list = "sd")
