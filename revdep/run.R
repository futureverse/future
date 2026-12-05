#!/usr/bin/env Rscript

## WORKAROUND: textshaping 1.1.0 needs a newer HarfBuzz than Rocky 8 has
## (https://github.com/r-lib/textshaping/issues/85); use 1.0.5 relabeled as 1.1.0.1
options(repos = c(textshaping_override = paste0("file://", path.expand("~/repos/textshaping-override")), getOption("repos")))

precheck <- function() {
  ## WORKAROUND: Remove checked pkgs that use file links, which otherwise
  ## produce warnings which are promoted to errors by revdepcheck.
  unlink("revdep/checks/aroma.affymetrix", recursive = TRUE)
}

revdepcheck.extras::run()
