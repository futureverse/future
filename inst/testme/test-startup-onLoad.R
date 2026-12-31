#' @tags startup onLoad

library(future)
options(future.debug = FALSE)

maxCores <- min(2L, parallelly::availableCores(methods = "system"))

plan("default")
strategy0 <- plan()
 
message("*** .onLoad() ...")
plan("default")
pkgname <- "future"

message("- .onLoad() w/out command-line options ...")
options(future.plan = NULL, future.cmdargs = NULL)
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(all(class(strategy) == class(strategy0)))
plan("default")
message("- .onLoad() w/out command-line options ... DONE")

message("- .onLoad() w/ -p 1 ...")
options(future.plan = NULL, future.cmdargs = c("-p", 1))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
## future.plan can be either a string or a future function
default <- getOption("future.plan", "sequential")
if (is.function(default)) default <- class(default)
stopifnot(inherits(strategy, default))
plan("default")
message("- .onLoad() w/ -p 1 ... DONE")

message("- .onLoad() w/ --parallel=1 ...")
plan("default")
options(future.plan = NULL, future.cmdargs = "-parallel=1")
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
## future.plan can be either a string or a future function
default <- getOption("future.plan", "sequential")
if (is.function(default)) default <- class(default)
stopifnot(inherits(strategy, default))
plan("default")
message("- .onLoad() w/ --parallel=1 ... DONE")

message("- .onLoad() w/ -p 2 ...")
options(future.plan = NULL, future.cmdargs = c("-p", 2))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
if (maxCores >= 2) {
  ## Exactly which type of 'multiprocess' future depends on R_FUTURE_PLAN
  stopifnot(inherits(strategy, "multiprocess"))
} else {
  stopifnot(all(class(strategy) == class(strategy0)))
}
plan("default")
message("- .onLoad() w/ -p 2 ... DONE")

message("- .onLoad() w/ -p 0 ...")
options(future.plan = NULL, future.cmdargs = c("-p", 0))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(all(class(strategy) == class(strategy0)))
plan("default")
message("- .onLoad() w/ -p 0 ... DONE")

message("- .onLoad() w/ -p -1 ...")
options(future.plan = NULL, future.cmdargs = c("-p", -1))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(all(class(strategy) == class(strategy0)))
plan("default")
message("- .onLoad() w/ -p -1 ... DONE")

message("- .onLoad() w/ -p foo ...")
options(future.plan = NULL, future.cmdargs = c("-p", "foo"))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(all(class(strategy) == class(strategy0)))
plan("default")
message("- .onLoad() w/ -p foo ... DONE")

message("- .onLoad() w/ R_FUTURE_PLAN = 'multisession' ...")
Sys.setenv(R_FUTURE_PLAN = "multisession")
options(future.plan = NULL, future.cmdargs = NULL)
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(inherits(strategy, "multisession"))
plan("default")
Sys.setenv(R_FUTURE_PLAN = "")
message("- .onLoad() w/ R_FUTURE_PLAN = 'multisession' ... DONE")

message("- .onLoad() w/ future.plan = 'multisession' ...")
options(future.plan = NULL, future.plan = 'multisession', future.cmdargs = NULL)
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(inherits(strategy, "multisession"))
plan("default")
message("- .onLoad() w/ future.plan = 'multisession' ... DONE")

message("- .onLoad() w/ R_FUTURE_PLAN = 'multisession' & -p 1 ...")
Sys.setenv(R_FUTURE_PLAN = "multisession")
options(future.plan = NULL, future.cmdargs = c("-p", 1))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(inherits(strategy, "multisession"))
plan("default")
Sys.setenv(R_FUTURE_PLAN = "")
message("- .onLoad() w/ R_FUTURE_PLAN = 'multisession' & -p 1 ... DONE")

message("- .onLoad() w/ future.plan = 'multisession' & -p 1 ...")
options(future.plan = 'multisession', future.cmdargs = c("-p", "1"))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(inherits(strategy, "multisession"))
plan("default")
message("- .onLoad() w/ future.plan = 'multisession' & -p 1 ... DONE")

message("- .onLoad() w/ future.plan = 'multisession' & -p 1 ...")
options(future.plan = multisession, future.cmdargs = c("-p", "1"))
.onLoad(pkgname, pkgname)
strategy <- plan("next")
print(strategy)
stopifnot(inherits(strategy, "multisession"))
plan("default")
message("- .onLoad() w/ future.plan = 'multisession' & -p 1 ... DONE")

message("- .onLoad() defers plan('default') until first plan() call ...")
Sys.setenv(R_FUTURE_PLAN = "nonexistent.pkg::dummy")
options(future.plan = NULL, future.cmdargs = NULL)
.onLoad(pkgname, pkgname)
res1 <- tryCatch(plan("next"), error = identity)
stopifnot(inherits(res1, "error"))
res2 <- tryCatch(plan("next"), error = identity)
stopifnot(inherits(res2, "error"))
plan("reset")
Sys.setenv(R_FUTURE_PLAN = "")
message("- .onLoad() defers plan('default') until first plan() call ... DONE")

message("- First plan('default') after .onLoad() returns configured default strategy ...")
Sys.setenv(R_FUTURE_PLAN = "multisession")
options(future.plan = NULL, future.cmdargs = NULL)
.onLoad(pkgname, pkgname)
o1 <- plan("default")
stopifnot(length(o1) == 1L, inherits(o1[[1L]], "multisession"))
plan("reset")
Sys.setenv(R_FUTURE_PLAN = "")
message("- First plan('default') after .onLoad() returns configured default strategy ... DONE")

message("- loadNamespace('future') with R_FUTURE_PLAN referencing pkg that imports future ...")
future_pkg_dir <- system.file(package = "future")
if (nzchar(future_pkg_dir) && file.exists(file.path(future_pkg_dir, "Meta", "package.rds"))) {
  local({
    tmpdir <- tempfile("future-test-541-")
    on.exit(unlink(tmpdir, recursive = TRUE), add = TRUE)
    pkgdir <- file.path(tmpdir, "dummy.backend")
    libdir <- file.path(tmpdir, "lib")
    dir.create(file.path(pkgdir, "R"), recursive = TRUE)
    dir.create(libdir, recursive = TRUE)
    writeLines(c(
      "Package: dummy.backend",
      "Version: 0.1.0",
      "Title: Dummy Future Backend",
      "Description: Dummy backend importing future.",
      "License: MIT",
      "Imports: future"
    ), file.path(pkgdir, "DESCRIPTION"))
    writeLines(c(
      "import(future)",
      "export(dummy)"
    ), file.path(pkgdir, "NAMESPACE"))
    writeLines(c(
      "dummy <- future::sequential",
      "class(dummy) <- c('dummy', class(dummy))"
    ), file.path(pkgdir, "R", "dummy.R"))

    libs <- c(libdir, dirname(future_pkg_dir), .libPaths())
    libs_str <- paste(unique(libs), collapse = .Platform$path.sep)
    r_bin <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "R.exe" else "R")
    rscript_bin <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")

    old_r_libs <- Sys.getenv("R_LIBS", unset = NA_character_)
    on.exit({
      if (is.na(old_r_libs)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS = old_r_libs)
    }, add = TRUE)
    Sys.setenv(R_LIBS = libs_str)

    status <- system2(r_bin, args = c("CMD", "INSTALL", "--no-multiarch", "--no-help", "-l", shQuote(libdir), shQuote(pkgdir)))
    stopifnot(status == 0L)

    old_plan_env <- Sys.getenv("R_FUTURE_PLAN", unset = NA_character_)
    on.exit({
      if (is.na(old_plan_env)) Sys.unsetenv("R_FUTURE_PLAN") else Sys.setenv(R_FUTURE_PLAN = old_plan_env)
    }, add = TRUE)
    Sys.setenv(R_FUTURE_PLAN = "dummy.backend::dummy")

    expr <- paste(
      "loadNamespace('future');",
      "o1 <- future::plan('default');",
      "stopifnot(length(o1) == 1L, inherits(o1[[1L]], 'dummy'));",
      "s <- future::plan('next');",
      "stopifnot(inherits(s, 'dummy'));",
      "stopifnot(identical(future::value(future::future(42L)), 42L))"
    )
    status <- system2(rscript_bin, args = c("--vanilla", "-e", shQuote(expr)))
    stopifnot(status == 0L)
  })
}
message("- loadNamespace('future') with R_FUTURE_PLAN referencing pkg that imports future ... DONE")

options(future.plan = NULL, future.cmdargs = NULL, future.availableCores.system = NULL, future.availableCores.fallback = NULL)

message("*** .onLoad() ... DONE")

