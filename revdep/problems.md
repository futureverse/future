# altdoc (0.7.3)

* GitHub: <https://github.com/etiennebacher/altdoc>
* Email: <mailto:etienne.bacher@protonmail.com>
* GitHub mirror: <https://github.com/cran/altdoc>

Run `revdepcheck::revdep_details(, "altdoc")` for more info

## In both

*   checking for non-standard things in the check directory ... NOTE
     ```
     Found the following files/directories:
       ‘testpkg3412a652033ae1’
     ```

# batchtools (0.9.18)

* GitHub: <https://github.com/mlr-org/batchtools>
* Email: <mailto:michellang@gmail.com>
* GitHub mirror: <https://github.com/cran/batchtools>

Run `revdepcheck::revdep_details(, "batchtools")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     ...
     dev3.wynton.ucsf.edu:pid3491363.R: Unable to initialize verbs NIC /sys/class/infiniband/mlx5_0 (unit 0:0)
     dev3.wynton.ucsf.edu:pid3491363: PSM3 can't open nic unit: 0 (err=23)
     dev3.wynton.ucsf.edu:pid3491363.R: Unable to create send CQ of size 5080 on mlx5_0: Cannot allocate memory
     dev3.wynton.ucsf.edu:pid3491363.R: Unable to initialize verbs NIC /sys/class/infiniband/mlx5_0 (unit 0:0)
     --------------------------------------------------------------------------
     No OpenFabrics connection schemes reported that they were able to be
     used on a specific port.  As such, the openib BTL (OpenFabrics
     support) will be disabled for this port.
     
       Local host:           dev3
       Local device:         mlx5_0
       Local port:           1
       CPCs attempted:       rdmacm, udcm
     --------------------------------------------------------------------------
     dev3.wynton.ucsf.edu:pid3491363: PSM3 can't open nic unit: 0 (err=23)
     dev3.wynton.ucsf.edu:pid3491363.R: Unable to create send CQ of size 5080 on mlx5_0: Cannot allocate memory
     dev3.wynton.ucsf.edu:pid3491363.R: Unable to initialize verbs NIC /sys/class/infiniband/mlx5_0 (unit 0:0)
     --------------------------------------------------------------------------
     Open MPI failed an OFI Libfabric library call (fi_endpoint).  This is highly
     unusual; your job may behave unpredictably (and/or abort) after this.
     
       Local host: dev3
       Location: mtl_ofi_component.c:513
       Error: Invalid argument (22)
     --------------------------------------------------------------------------
     ```

*   checking for detritus in the temp directory ... NOTE
     ```
     Found the following files/directories:
       ‘ompi.dev3.34002’
     ```

# bayesian (1.0.1)

* GitHub: <https://github.com/hsbadr/bayesian>
* Email: <mailto:badr@jhu.edu>
* GitHub mirror: <https://github.com/cran/bayesian>

Run `revdepcheck::revdep_details(, "bayesian")` for more info

## In both

*   checking S3 generic/method consistency ... NOTE
     ```
     Mismatches for apparent methods not registered:
     check_args:
       function(object, call)
     check_args.bayesian:
       function(object)
     See section ‘Registering S3 methods’ in the ‘Writing R Extensions’
     manual.
     ```

# bspcov (1.0.3)

* GitHub: <https://github.com/statjs/bspcov>
* Email: <mailto:kwlee1718@gmail.com>
* GitHub mirror: <https://github.com/cran/bspcov>

Run `revdepcheck::revdep_details(, "bspcov")` for more info

## In both

*   checking examples ... ERROR
     ```
     ...
     Error:
     ! `rerun()` was deprecated in purrr 1.0.0 and is now defunct.
     ℹ Please use `map()` instead.
       # Previously
     rerun(100, CholWishart::rInvWishart(1, param_initpost$nu, param_initpost$A)[, ,
     1] %>% Matrix::Matrix(sparse = T) %>% Matrix::band(k1 = -k, k2 = k) %>%
     pd_adjustment_Matrix(eps = eps))
     
       # Now
     map(1:100, ~ CholWishart::rInvWishart(1, param_initpost$nu, param_initpost$A)[,
     ,
     1] %>% Matrix::Matrix(sparse = T) %>% Matrix::band(k1 = -k, k2 = k) %>%
     pd_adjustment_Matrix(eps = eps))
     Backtrace:
         ▆
      1. ├─bspcov::bandPPP(X, 2, 0.01, nsample = 100)
      2. │ ├─... %>% purrr::map(~ matrixcalc::vech(as.matrix(.x))) at bspcov/R/bandPPP.R:79:3
      3. │ └─purrr::rerun(...)
      4. │   └─lifecycle::deprecate_stop(...)
      5. │     └─lifecycle:::deprecate_stop0(msg)
      6. │       └─rlang::cnd_signal(...)
      7. └─purrr::map(., ~matrixcalc::vech(as.matrix(.x)))
      8.   └─purrr:::map_(.type = "list", .x, .f, ..., .progress = .progress)
      9.     └─purrr:::vctrs_vec_compat(.x, .purrr_user_env)
     Execution halted
     ```

# ceRNAnetsim (1.26.0)

* GitHub: <https://github.com/selcenari/ceRNAnetsim>
* Email: <mailto:selcenarii@gmail.com>

Run `revdepcheck::revdep_details(, "ceRNAnetsim")` for more info

## In both

*   checking R code for possible problems ... NOTE
     ```
     find_node_perturbation: no visible binding for global variable
       ‘perturbation_efficiency’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/find_node_perturbation.R:80-85)
     find_node_perturbation: no visible binding for global variable
       ‘perturbed_count’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/find_node_perturbation.R:80-85)
     simulate: no visible binding for global variable ‘avg_count_current’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:53-78)
     simulate: no visible binding for global variable ‘avg_count_pre’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:53-78)
     simulate: no visible binding for global variable ‘avg_count_current’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:80)
     simulate: no visible binding for global variable ‘avg_count_pre’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:80)
     simulate: no visible binding for global variable ‘avg_count_current’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:86-110)
     simulate: no visible binding for global variable ‘avg_count_pre’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:86-110)
     simulate: no visible binding for global variable ‘avg_count_current’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:112)
     simulate: no visible binding for global variable ‘avg_count_pre’
       (/scratch/henrik/revdep/future/checks/ceRNAnetsim/new/ceRNAnetsim.Rcheck/00_pkg_src/ceRNAnetsim/R/simulate.R:112)
     Undefined global functions or variables:
       avg_count_current avg_count_pre perturbation_efficiency
       perturbed_count
     ```

# chevreulShiny (1.6.0)

* GitHub: <https://github.com/cobriniklab/chevreulShiny>
* Email: <mailto:kevin.stachelek@gmail.com>

Run `revdepcheck::revdep_details(, "chevreulShiny")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
     License stub is invalid DCF.
     ```

# ChromSCape (1.24.0)

* GitHub: <https://github.com/vallotlab/ChromSCape>
* Email: <mailto:pacome.pr@gmail.com>

Run `revdepcheck::revdep_details(, "ChromSCape")` for more info

## In both

*   checking for hidden files and directories ... NOTE
     ```
     Found the following hidden files and directories:
       .BBSoptions
     These were most likely included in error. See section ‘Package
     structure’ in the ‘Writing R Extensions’ manual.
     ```

*   checking R code for possible problems ... NOTE
     ```
     ...
     plot_top_TF_scExp: no visible binding for global variable ‘TF’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/plotting_functions.R:1212-1215)
     plot_top_TF_scExp: no visible binding for global variable ‘TF’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/plotting_functions.R:1216-1222)
     plot_top_TF_scExp: no visible binding for global variable ‘TF’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/plotting_functions.R:1225-1228)
     plot_top_TF_scExp: no visible binding for global variable ‘TF’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/plotting_functions.R:1229-1235)
     rebin_helper: no visible binding for global variable ‘new_row’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/preprocessing_filtering_reduction.R:869-870)
     rebin_helper: no visible binding for global variable ‘origin_value’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/preprocessing_filtering_reduction.R:869-870)
     rebin_matrix: no visible binding for global variable ‘group’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/preprocessing_filtering_reduction.R:1007)
     subset_bam_call_peaks: no visible binding for global variable
       ‘merged_bam’
       (/scratch/henrik/revdep/future/checks/ChromSCape/new/ChromSCape.Rcheck/00_pkg_src/ChromSCape/R/peak_calling.R:118-119)
     Undefined global functions or variables:
       CheA3_TF_nTargets Component Fri_cyto Gain_or_Loss Gene TF V1 V2
       absolute_value cluster clusterConsensus cytoBand files_dir_list genes
       group head k merged_bam molecule ncells new_row orientation
       origin_value percent_active run_tsne sample_id total_counts
     Consider adding
       importFrom("utils", "head")
     to your NAMESPACE file.
     ```

# conformalInference.fd (1.1.1)

* GitHub: <https://github.com/ryantibs/conformal>
* Email: <mailto:paolo.vergottini@gmail.com>
* GitHub mirror: <https://github.com/cran/conformalInference.fd>

Run `revdepcheck::revdep_details(, "conformalInference.fd")` for more info

## In both

*   checking S3 generic/method consistency ... NOTE
     ```
     Mismatches for apparent methods not registered:
     max:
       function(..., na.rm)
     max.lol:
       function(l)
     
     min:
       function(..., na.rm)
     min.lol:
       function(l)
     See section ‘Registering S3 methods’ in the ‘Writing R Extensions’
     manual.
     ```

# CrcBiomeScreen (1.2.0)

* GitHub: <https://github.com/omicsForestry/CrcBiomeScreen>
* Email: <mailto:ngzh5554@leeds.ac.uk>

Run `revdepcheck::revdep_details(, "CrcBiomeScreen")` for more info

## In both

*   checking package subdirectories ... NOTE
     ```
     Problems with news in ‘NEWS.md’:
       Cannot extract version info from the following section titles:
         Overview
         New Features
         Documentation and Testing
         Technical and Compliance Updates
         Future Plans
     ```

# crossmap (0.5.0)

* GitHub: <https://github.com/rossellhayes/crossmap>
* Email: <mailto:alexander@rossellhayes.com>
* GitHub mirror: <https://github.com/cran/crossmap>

Run `revdepcheck::revdep_details(, "crossmap")` for more info

## In both

*   checking examples ... ERROR
     ```
     Running examples in ‘crossmap-Ex.R’ failed
     The error most likely occurred in:
     
     > ### Name: cross_fit
     > ### Title: Cross map a model across multiple formulas, subsets, and weights
     > ### Aliases: cross_fit
     > 
     > ### ** Examples
     > 
     > cross_fit(mtcars, mpg ~ wt, cyl)
     Warning: Using `by = character()` to perform a cross join was deprecated in dplyr 1.1.0.
     ℹ Please use `cross_join()` instead.
     ℹ The deprecated feature was likely used in the crossmap package.
       Please report the issue at <https://github.com/rossellhayes/crossmap/issues>.
     Error:
     ! `lift()` was deprecated in purrr 1.0.0 and is now defunct.
     Backtrace:
         ▆
      1. └─crossmap::cross_fit(mtcars, mpg ~ wt, cyl)
      2.   └─crossmap:::cross_fit_internal(...) at crossmap/R/cross_fit.R:72:3
      3.     └─purrr::lift(tidy) at crossmap/R/cross_fit_internal.R:46:3
      4.       └─lifecycle::deprecate_stop("1.0.0", "lift()")
      5.         └─lifecycle:::deprecate_stop0(msg)
      6.           └─rlang::cnd_signal(...)
     Execution halted
     ```

*   checking tests ...
     ```
     ...
         5. │   └─rlang::eval_bare(quo_get_expr(.quo), quo_get_env(.quo))
         6. └─crossmap::cross_fit(df, x ~ m, n, errors = "warn")
         7.   └─crossmap:::cross_fit_internal(...) at crossmap/R/cross_fit.R:72:3
         8.     └─purrr::lift(tidy) at crossmap/R/cross_fit_internal.R:46:3
         9.       └─lifecycle::deprecate_stop("1.0.0", "lift()")
        10.         └─lifecycle:::deprecate_stop0(msg)
        11.           └─rlang::cnd_signal(...)
       ── Error ('test-cross_fit_glm.R:11:3'): cross_fit_glm ──────────────────────────
       <lifecycle_error_deprecated/defunctError/rlang_error/error/condition>
       Error: `lift()` was deprecated in purrr 1.0.0 and is now defunct.
       Backtrace:
           ▆
        1. ├─base::suppressWarnings(...) at test-cross_fit_glm.R:11:3
        2. │ └─base::withCallingHandlers(...)
        3. └─crossmap::cross_fit_glm(...)
        4.   └─crossmap:::cross_fit_internal(...) at crossmap/R/cross_fit_glm.R:29:3
        5.     └─purrr::lift(tidy) at crossmap/R/cross_fit_internal.R:46:3
        6.       └─lifecycle::deprecate_stop("1.0.0", "lift()")
        7.         └─lifecycle:::deprecate_stop0(msg)
        8.           └─rlang::cnd_signal(...)
       
       [ FAIL 14 | WARN 0 | SKIP 2 | PASS 161 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# cSEM (0.7.1)

* GitHub: <https://github.com/FloSchuberth/cSEM>
* Email: <mailto:f.schuberth@utwente.nl>
* GitHub mirror: <https://github.com/cran/cSEM>

Run `revdepcheck::revdep_details(, "cSEM")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespace in Imports field not imported from: ‘Rdpack’
       All declared Imports should be used.
     ```

# doppelgangR (1.42.0)

* GitHub: <https://github.com/lwaldron/doppelgangR>
* Email: <mailto:lwaldron.research@gmail.com>

Run `revdepcheck::revdep_details(, "doppelgangR")` for more info

## In both

*   checking package subdirectories ... NOTE
     ```
     Found the following CITATION file in a non-standard place:
       CITATION.cff
     Most likely ‘inst/CITATION’ should be used instead.
     ```

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) mst.mle.Rd:118: Escaped LaTeX specials: \&
     ```

# envi (1.0.1)

* GitHub: <https://github.com/lance-waller-lab/envi>
* Email: <mailto:ian.buller@alumni.emory.edu>
* GitHub mirror: <https://github.com/cran/envi>

Run `revdepcheck::revdep_details(, "envi")` for more info

## In both

*   checking whether package ‘envi’ can be installed ... WARNING
     ```
     Found the following significant warnings:
       Warning: no DISPLAY variable so Tk is not available
     See ‘/scratch/henrik/revdep/future/checks/envi/new/envi.Rcheck/00install.out’ for details.
     ```

# flowGraph (1.22.0)

* GitHub: <https://github.com/aya49/flowGraph>
* Email: <mailto:aya43@sfu.ca>

Run `revdepcheck::revdep_details(, "flowGraph")` for more info

## In both

*   checking R code for possible problems ... NOTE
     ```
     get_child: no visible binding for global variable ‘no_cores’
       (/scratch/henrik/revdep/future/checks/flowGraph/new/flowGraph.Rcheck/00_pkg_src/flowGraph/R/00_flowGraphSubset_constructor.R:181-187)
     get_paren: no visible binding for global variable ‘no_cores’
       (/scratch/henrik/revdep/future/checks/flowGraph/new/flowGraph.Rcheck/00_pkg_src/flowGraph/R/00_flowGraphSubset_constructor.R:222-229)
     ms_psig: no visible binding for global variable ‘meta’
       (/scratch/henrik/revdep/future/checks/flowGraph/new/flowGraph.Rcheck/00_pkg_src/flowGraph/R/00_flowGraphSubset_constructor.R:296)
     Undefined global functions or variables:
       meta no_cores
     ```

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) fg_get_graph.Rd:13: Lost braces
         13 | A list containing two data frames (\code{v} and ]code{e})
            |                                                      ^
     checkRd: (-1) ggdf.Rd:22: Lost braces
         22 | code{ggdf} adds to the data frames \code{v} and \code{e} in slot
            |     ^
     ```

*   checking for non-standard things in the check directory ... NOTE
     ```
     Found the following files/directories:
       ‘temp’ ‘tmp’
     ```

# future.batchtools (0.32.0)

* GitHub: <https://github.com/futureverse/future.batchtools>
* Email: <mailto:henrikb@braju.com>
* GitHub mirror: <https://github.com/cran/future.batchtools>

Run `revdepcheck::revdep_details(, "future.batchtools")` for more info

## In both

*   checking for non-standard things in the check directory ... NOTE
     ```
     Found the following files/directories:
       ‘.future-set-during-startup’
     ```

# genBaRcode (1.2.8)

* Email: <mailto:lars.thielecke@tu-dresden.de>
* GitHub mirror: <https://github.com/cran/genBaRcode>

Run `revdepcheck::revdep_details(, "genBaRcode")` for more info

## In both

*   checking tests ...
     ```
       Running ‘testthat.R’
      ERROR
     Running the tests in ‘tests/testthat.R’ failed.
     Complete output:
       > library(testthat)
       > library(genBaRcode)
       > 
       > test_check("genBaRcode")
       Saving _problems/test_raw_data_functions-72.R
       [ FAIL 1 | WARN 3 | SKIP 0 | PASS 49 ]
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test_raw_data_functions.R:72:3'): processingRawData - extractBarcodes ──
       Expected `res$warnings` to equal `wM`.
       Differences:
       Lengths differ: 2 is not 1
       
       [ FAIL 1 | WARN 3 | SKIP 0 | PASS 49 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# googleTagManageR (0.2.0)

* Email: <mailto:r@jamescottrill.co.uk>
* GitHub mirror: <https://github.com/cran/googleTagManageR>

Run `revdepcheck::revdep_details(, "googleTagManageR")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘assertthat’ ‘future’ ‘httr’
       All declared Imports should be used.
     ```

# GSVA (3.0.9)

* GitHub: <https://github.com/rcastelo/GSVA>
* Email: <mailto:robert.castelo@upf.edu>

Run `revdepcheck::revdep_details(, "GSVA")` for more info

## In both

*   checking examples ... ERROR
     ```
     ...
     ℹ Reading the metadata of '/scratch/hb/RtmpW7Pzdn/working_dir/RtmpBWYpYV/file3445897f904f73.h5'
     ℹ Restored a SummarizedExperiment object with 10 rows and 30 columns
     > 
     > ## check that the loaded ranks provide the
     > ## same scores as the original ranks
     > loaded_es <- gsvaColScores(loaded_gsvacolranks)
     ℹ GSVA version 3.0.9
     ℹ GSVA dense (classical) algorithm
     ℹ Maximum available memory of the job (90%): 43.200 GiB
     ℹ Calculations with on-disk input data loaded in main memory fit in the maximum available main memory
     ℹ Loading input expression data into main memory
     ✔ Calculations finished
     > identical(es, loaded_es)
     [1] TRUE
     > 
     > ## the same using Apache Parquet files
     > if (requireNamespace("arrow", quietly=TRUE)) {
     +     ranksfile <- tempfile(fileext=".parquet")
     +     saveParquetGSVA(gsvacolranks, ranksfile)
     +     loaded_gsvacolranks <- loadParquetGSVA(ranksfile)
     +     loaded_es <- gsvaColScores(loaded_gsvacolranks)
     +     all.equal(es, loaded_es, check.attributes=FALSE)
     + }
     Error: NotImplemented: Support for codec 'zstd' not built
     Execution halted
     ```

*   checking tests ...
     ```
     ...
       
       ERROR in test_parquetduckdbbackend: Error : NotImplemented: Support for codec 'zstd' not built
       ERROR in test_parquetreplacefile: Error : NotImplemented: Support for codec 'zstd' not built
       ERROR in test_parquetserialization: Error : NotImplemented: Support for codec 'zstd' not built
       ERROR in test_serializationpaths: Error : NotImplemented: Support for codec 'zstd' not built
       ERROR in test_serializationscoresandeset: Error : NotImplemented: Support for codec 'zstd' not built
       
       Test files with failing tests
       
          test_mapReduce.R 
            test_mapReduceParquet 
            test_mapReduceRedo 
            test_mapReduceScoresOutput 
       
          test_serialization.R 
            test_parquetduckdbbackend 
            test_parquetreplacefile 
            test_parquetserialization 
            test_serializationpaths 
            test_serializationscoresandeset 
       
       
       Error in BiocGenerics:::testPackage("GSVA") : 
         unit tests failed for package GSVA
       Execution halted
     ```

# infercnv (1.30.0)

* GitHub: <https://github.com/broadinstitute/inferCNV>
* Email: <mailto:cgeorges@broadinstitute.org>

Run `revdepcheck::revdep_details(, "infercnv")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Unexported object imported by a ':::' call: ‘HiddenMarkov:::makedensity’
       See the note in ?`:::` about the use of this operator.
     ```

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) run.Rd:268: Lost braces; missing escapes or markup?
        268 | \item{require_DE_all_normals}{If mask_nonDE_genes is set, those genes will be masked only if they are are found as DE according to test.use and mask_nonDE_pval in each of the comparisons to normal cells options: {"any", "most", "all"} (default: "any")
            |                                                                                                                                                                                                                     ^
     ```

# InPAS (2.22.0)

* Email: <mailto:jou@morgridge.org>

Run `revdepcheck::revdep_details(, "InPAS")` for more info

## In both

*   checking Rd metadata ... NOTE
     ```
     Invalid package aliases in Rd file 'InPAS.Rd':
       ‘-package’
     ```

# ivmte (1.4.0)

* Email: <mailto:jkcshea@uchicago.edu>
* GitHub mirror: <https://github.com/cran/ivmte>

Run `revdepcheck::revdep_details(, "ivmte")` for more info

## In both

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) sTsls.Rd:17: Lost braces; missing escapes or markup?
         17 | \item{pi}{the matrix E[XZ']E[ZZ']^{-1}}
            |                                   ^
     checkRd: (-1) sTslsSplines.Rd:20: Lost braces; missing escapes or markup?
         20 | \item{pi}{matrix, corresponds to E[XZ']E[ZZ']^{-1}, the first stage
            |                                               ^
     ```

# MAI (1.20.0)

* GitHub: <https://github.com/KechrisLab/MAI>
* Email: <mailto:Jonathan.Dekermanjian@CUAnschutz.edu>

Run `revdepcheck::revdep_details(, "MAI")` for more info

## In both

*   checking top-level files ... NOTE
     ```
     File
       LICENSE
     is not mentioned in the DESCRIPTION file.
     ```

# mistyR (1.22.0)

* GitHub: <https://github.com/saezlab/mistyR>
* Email: <mailto:jovan.tanevski@uni-heidelberg.de>

Run `revdepcheck::revdep_details(, "mistyR")` for more info

## In both

*   checking R code for possible problems ... NOTE
     ```
     ...
     plot_view_contributions: no visible binding for global variable ‘view’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/plots.R:131-137)
     run_misty : <anonymous>: no visible binding for global variable ‘p’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/misty.R:256-264)
     run_misty : <anonymous>: no visible binding for global variable
       ‘intra.RMSE’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/misty.R:328-356)
     run_misty : <anonymous>: no visible binding for global variable
       ‘multi.RMSE’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/misty.R:328-356)
     run_misty : <anonymous>: no visible binding for global variable
       ‘intra.R2’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/misty.R:328-356)
     run_misty : <anonymous>: no visible binding for global variable
       ‘multi.R2’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/misty.R:328-356)
     svm_model: no visible binding for global variable ‘index’
       (/scratch/henrik/revdep/future/checks/mistyR/new/mistyR.Rcheck/00_pkg_src/mistyR/R/model-functions.R:422-446)
     Undefined global functions or variables:
       .PT Importance Predictor Target fraction index intra.R2 intra.RMSE
       measure multi.R2 multi.RMSE nsamples p prediction sd target total ts
       value view
     Consider adding
       importFrom("stats", "sd", "ts")
     to your NAMESPACE file.
     ```

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) collect_results.Rd:32: Lost braces; missing escapes or markup?
         32 |             for all performance measures for each {target} over all samples.}
            |                                                   ^
     ```

*   checking for non-standard things in the check directory ... NOTE
     ```
     Found the following files/directories:
       ‘results’
     ```

# mlr3resampling (2026.9.24)

* GitHub: <https://github.com/tdhock/mlr3resampling>
* Email: <mailto:toby.hocking@r-project.org>
* GitHub mirror: <https://github.com/cran/mlr3resampling>

Run `revdepcheck::revdep_details(, "mlr3resampling")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     ...
     dev3.wynton.ucsf.edu:pid1610420.R: Unable to initialize verbs NIC /sys/class/infiniband/mlx5_0 (unit 0:0)
     dev3.wynton.ucsf.edu:pid1610420: PSM3 can't open nic unit: 0 (err=23)
     dev3.wynton.ucsf.edu:pid1610420.R: Unable to create send CQ of size 5080 on mlx5_0: Cannot allocate memory
     dev3.wynton.ucsf.edu:pid1610420.R: Unable to initialize verbs NIC /sys/class/infiniband/mlx5_0 (unit 0:0)
     --------------------------------------------------------------------------
     No OpenFabrics connection schemes reported that they were able to be
     used on a specific port.  As such, the openib BTL (OpenFabrics
     support) will be disabled for this port.
     
       Local host:           dev3
       Local device:         mlx5_0
       Local port:           1
       CPCs attempted:       rdmacm, udcm
     --------------------------------------------------------------------------
     dev3.wynton.ucsf.edu:pid1610420: PSM3 can't open nic unit: 0 (err=23)
     dev3.wynton.ucsf.edu:pid1610420.R: Unable to create send CQ of size 5080 on mlx5_0: Cannot allocate memory
     dev3.wynton.ucsf.edu:pid1610420.R: Unable to initialize verbs NIC /sys/class/infiniband/mlx5_0 (unit 0:0)
     --------------------------------------------------------------------------
     Open MPI failed an OFI Libfabric library call (fi_endpoint).  This is highly
     unusual; your job may behave unpredictably (and/or abort) after this.
     
       Local host: dev3
       Location: mtl_ofi_component.c:513
       Error: Invalid argument (22)
     --------------------------------------------------------------------------
     ```

# mlr3summary (0.1.2)

* GitHub: <https://github.com/mlr-org/mlr3summary>
* Email: <mailto:dandls.datascience@gmail.com>
* GitHub mirror: <https://github.com/cran/mlr3summary>

Run `revdepcheck::revdep_details(, "mlr3summary")` for more info

## In both

*   checking Rd cross-references ... NOTE
     ```
     Unknown package ‘fastshap’ in Rd xrefs
     ```

# multiverse (0.6.2)

* GitHub: <https://github.com/MUCollective/multiverse>
* Email: <mailto:abhraneel@u.northwestern.edu>
* GitHub mirror: <https://github.com/cran/multiverse>

Run `revdepcheck::revdep_details(, "multiverse")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.1.0 because package code uses the pipe
       |> or function shorthand \(...) syntax added in R 4.1.0.
       File(s) using such syntax:
         ‘accessors.R’ ‘export_json.R’ ‘extract.R’
     ```

# nfl4th (2.0.0)

* GitHub: <https://github.com/nflverse/nfl4th>
* Email: <mailto:bbaldwin206@gmail.com>
* GitHub mirror: <https://github.com/cran/nfl4th>

Run `revdepcheck::revdep_details(, "nfl4th")` for more info

## In both

*   checking whether startup messages can be suppressed ... NOTE
     ```
     ! GitHub.com seems offline, and `options(nfl4th.keep_games)` is not set to TRUE. Deleting the games cache, and predictions may not be available without an internet connection.
     
     It looks like this package (or a package it requires) has a startup
     message which cannot be suppressed: see ?packageStartupMessage.
     ```

# OutSeekR (1.1.0)

* Email: <mailto:pboutros@sbpdiscovery.org>
* GitHub mirror: <https://github.com/cran/OutSeekR>

Run `revdepcheck::revdep_details(, "OutSeekR")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘future’ ‘truncnorm’
       All declared Imports should be used.
     ```

# photosynthesis (2.1.5)

* GitHub: <https://github.com/cdmuir/photosynthesis>
* Email: <mailto:cdmuir@wisc.edu>
* GitHub mirror: <https://github.com/cran/photosynthesis>

Run `revdepcheck::revdep_details(, "photosynthesis")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.1.0 because package code uses the pipe
       |> or function shorthand \(...) syntax added in R 4.1.0.
       File(s) using such syntax:
         ‘bake-par.R’ ‘bake.R’ ‘calculated-parameters.R’ ‘conductance.R’
         ‘constants.R’ ‘enviro-par.R’ ‘fit_aq_response.R’
         ‘fit_aq_response2.Rd’ ‘fit_photosynthesis.R’ ‘fit_r_light.R’
         ‘fit_r_light2.Rd’ ‘leaf-par.R’ ‘make_parameters.R’ ‘models.R’
         ‘parameter_names.R’ ‘photosynthesis.R’ ‘read_licor.R’
         ‘simulate_error.R’ ‘simulate_error.Rd’ ‘utils.R’
     ```

# powRICLPM (0.2.1)

* GitHub: <https://github.com/JeroenDMulder/powRICLPM>
* Email: <mailto:j.d.mulder@uu.nl>
* GitHub mirror: <https://github.com/cran/powRICLPM>

Run `revdepcheck::revdep_details(, "powRICLPM")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.1.0 because package code uses the pipe
       |> or function shorthand \(...) syntax added in R 4.1.0.
       File(s) using such syntax:
         ‘save.R’
     ```

# Prostar (1.46.0)

* GitHub: <https://github.com/edyp-lab/Prostar>
* Email: <mailto:samuel.wieczorek@cea.fr>

Run `revdepcheck::revdep_details(, "Prostar")` for more info

## In both

*   checking for hidden files and directories ... NOTE
     ```
     Found the following hidden files and directories:
       docs/.nojekyll
     These were most likely included in error. See section ‘Package
     structure’ in the ‘Writing R Extensions’ manual.
     ```

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘DT’ ‘R.utils’ ‘RColorBrewer’ ‘XML’ ‘colourpicker’ ‘future’ ‘ggplot2’
       ‘gtools’ ‘markdown’ ‘rclipboard’ ‘sass’ ‘shinyTree’ ‘shinyWidgets’
       All declared Imports should be used.
     ```

*   checking files in ‘vignettes’ ... NOTE
     ```
     The following files look like leftovers/mistakes:
       ‘Prostar_UserManual.log’
     Please remove them from your package.
     ```

# pseudohouseholds (0.1.1)

* GitHub: <https://github.com/chris31415926535/pseudohouseholds>
* Email: <mailto:christopher.a.belanger@gmail.com>
* GitHub mirror: <https://github.com/cran/pseudohouseholds>

Run `revdepcheck::revdep_details(, "pseudohouseholds")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.1.0 because package code uses the pipe
       |> or function shorthand \(...) syntax added in R 4.1.0.
       File(s) using such syntax:
         ‘pseudohouseholds.R’
     ```

# remiod (1.0.2)

* GitHub: <https://github.com/xsswang/remiod>
* Email: <mailto:xwang@imedacs.com>
* GitHub mirror: <https://github.com/cran/remiod>

Run `revdepcheck::revdep_details(, "remiod")` for more info

## In both

*   checking S3 generic/method consistency ... NOTE
     ```
     Mismatches for apparent methods not registered:
     rep:
       function(x, ...)
     rep.data.frame:
       function(x, times)
     See section ‘Registering S3 methods’ in the ‘Writing R Extensions’
     manual.
     ```

# sapfluxnetr (0.1.5)

* GitHub: <https://github.com/sapfluxnet/sapfluxnetr>
* Email: <mailto:victorgrandagarcia@gmail.com>
* GitHub mirror: <https://github.com/cran/sapfluxnetr>

Run `revdepcheck::revdep_details(, "sapfluxnetr")` for more info

## In both

*   checking tests ...
     ```
     ...
       Saving _problems/test-sfn_data_classes-327.R
       [ FAIL 1 | WARN 0 | SKIP 19 | PASS 324 ]
       
       ══ Skipped tests (19) ══════════════════════════════════════════════════════════
       • On CRAN (19): 'test-metrics.R:345:3', 'test-metrics.R:412:3',
         'test-metrics.R:459:3', 'test-metrics.R:506:3', 'test-metrics.R:605:3',
         'test-metrics.R:672:3', 'test-metrics.R:694:3', 'test-metrics.R:716:3',
         'test-metrics.R:738:3', 'test-metrics.R:760:3', 'test-metrics.R:782:3',
         'test-metrics.R:804:3', 'test-metrics.R:872:3', 'test-metrics.R:897:3',
         'test-metrics.R:986:3', 'test-metrics.R:1019:3', 'test-metrics.R:1053:3',
         'test-metrics.R:1087:3', 'test-sfn_data_classes.R:60:3'
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Error ('test-sfn_data_classes.R:327:3'): get methods returns the correct object ──
       <purrr_error_indexed/rlang_error/error/condition>
       Error in `purrr::map(., dplyr::rename, TIMESTAMP = ".x[[i]]")`: i In index: 1.
       i With name: ARG_TRE.
       Caused by error in `.f()`:
       ! Can't rename columns that don't exist.
       x Column `.x[[i]]` doesn't exist.
       
       [ FAIL 1 | WARN 0 | SKIP 19 | PASS 324 ]
       Error:
       ! Test failures.
       Execution halted
     ```

*   checking re-building of vignette outputs ... ERROR
     ```
     ...
       4. │   └─... %>% purrr::map(~ tibble::as_tibble(.x)) at sapfluxnetr/R/sfn_data_methods.R:798:5
       5. ├─purrr::map(., ~tibble::as_tibble(.x))
       6. │ └─purrr:::map_(.type = "list", .x, .f, ..., .progress = .progress)
       7. │   └─purrr:::vctrs_vec_compat(.x, .purrr_user_env)
       8. └─purrr::map(., dplyr::rename, TIMESTAMP = ".x[[i]]")
       9.   └─purrr:::map_(.type = "list", .x, .f, ..., .progress = .progress)
      10.     ├─purrr:::with_indexed_errors(...)
      11.     │ └─base::withCallingHandlers(...)
      12.     ├─dplyr (local) .f(.x_i, ...)
      13.     └─dplyr:::rename.data.frame(.x_i, ...)
     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     
     Error: processing vignette 'sfn-data-classes.Rmd' failed with diagnostics:
     ℹ In index: 1.
     ℹ With name: ARG_TRE.
     Caused by error in `.f()`:
     ! Can't rename columns that don't exist.
     ✖ Column `.x[[i]]` doesn't exist.
     --- failed re-building ‘sfn-data-classes.Rmd’
     
     SUMMARY: processing the following file failed:
       ‘sfn-data-classes.Rmd’
     
     Error: Vignette re-building failed.
     Execution halted
     ```

# SCArray.sat (1.14.0)

* GitHub: <https://github.com/AbbVie-ComputationalGenomics/SCArray>
* Email: <mailto:xiuwen.zheng@abbvie.com>

Run `revdepcheck::revdep_details(, "SCArray.sat")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Unexported objects imported by ':::' calls:
       ‘Seurat:::DEmethods_counts’ ‘Seurat:::DEmethods_nocorrect’
       ‘Seurat:::FastExpMean’ ‘Seurat:::FastLogVMR’ ‘Seurat:::NBResiduals’
       ‘Seurat:::UpdateKey’ ‘Seurat:::ValidateDataForMerge’
       See the note in ?`:::` about the use of this operator.
     ```

# sdmTMB (1.2.0)

* GitHub: <https://github.com/sdmTMB/sdmTMB>
* Email: <mailto:sean@seananderson.ca>
* GitHub mirror: <https://github.com/cran/sdmTMB>

Run `revdepcheck::revdep_details(, "sdmTMB")` for more info

## In both

*   checking tests ...
     ```
     ...
         'test-truncated-dists.R:130:3', 'test-utm-conversions.R:2:3',
         'test-without-spatial.R:2:3', 'test-waywiser.R:2:3', 'test-waywiser.R:41:3',
         'test-waywiser.R:71:3', 'test-waywiser.R:95:3', 'test-zero-one-map.R:203:3'
       • {sdmTMBextra} is not installed (1): 'test-rtmb-fields.R:240:3'
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test-rtmb-families.R:481:3'): censored beta-binomial fits sum the shorter side with a precision check ──
       Expected `fit_auto <- fit("auto", silent = FALSE)` to throw a message.
       ── Failure ('test-rtmb-families.R:483:3'): censored beta-binomial fits sum the shorter side with a precision check ──
       Expected `which(fit_auto$tmb_data$cens_direct == 1L)` to be identical to 1L.
       Differences:
         `actual`:  
       `expected`: 1
       
       ── Failure ('test-rtmb-families.R:489:3'): censored beta-binomial fits sum the shorter side with a precision check ──
       Expected `sqrt(diag(fit_auto$sd_report$cov.fixed))` to equal `sqrt(diag(fit_direct$sd_report$cov.fixed))`.
       Differences:
         `actual`: 0.0736078 0.0619672 0.2180376
       `expected`: 0.0736083 0.0619673 0.2180365
       
       
       [ FAIL 3 | WARN 1 | SKIP 341 | PASS 4221 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# Seqtometry (1.2.0)

* GitHub: <https://github.com/HawigerLab/Seqtometry>
* Email: <mailto:robert.kousnetsov@health.slu.edu>

Run `revdepcheck::revdep_details(, "Seqtometry")` for more info

## In both

*   checking examples ... WARNING
     ```
     Found the following significant warnings:
     
       Warning in .local(x, ...) : 'quickPerCellQC' is deprecated.
       Warning in .local(x, ...) : 'normalizeCounts' is deprecated.
       Warning in .local(x, ...) : 'quickPerCellQC' is deprecated.
       Warning in .local(x, ...) : 'normalizeCounts' is deprecated.
     Deprecated functions may be defunct as soon as of the next release of
     R.
     See ?Deprecated.
     ```

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘DelayedMatrixStats’ ‘sparseMatrixStats’
       All declared Imports should be used.
     ```

*   checking R code for possible problems ... NOTE
     ```
     score: warning in assert_list(signatures, type = "character"): partial
       argument match of 'type' to 'types'
       (/scratch/henrik/revdep/future/checks/Seqtometry/new/Seqtometry.Rcheck/00_pkg_src/Seqtometry/R/score.R:58)
     ```

# shiny (1.16.1)

* GitHub: <https://github.com/rstudio/shiny>
* Email: <mailto:carson@posit.co>
* GitHub mirror: <https://github.com/cran/shiny>

Run `revdepcheck::revdep_details(, "shiny")` for more info

## In both

*   checking tests ...
     ```
     ...
         'test-tabPanel.R:66:1', 'test-tabPanel.R:73:1', 'test-tabPanel.R:83:1',
         'test-test-server.R:292:3', 'test-test-shinyAppTemplate.R:30:1',
         'test-timer.R:4:1', 'test-utils.R:210:3',
         'test-zzz-st2-busy-indicators.R:1:1', 'test-zzz-st2-download.R:1:1',
         'test-zzz-st2-error-console.R:1:1', 'test-zzz-st2-file-upload.R:1:1',
         'test-zzz-st2-input-date.R:1:1'
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test-otel-label.R:33:3'): otel_span_label_reactive generates correct labels ──
       Expected `result` to equal "reactive event <anonymous>".
       Differences:
       `actual`:   "reactive event fn_name"    
       `expected`: "reactive event <anonymous>"
       
       ── Failure ('test-otel-label.R:150:3'): otel_span_label_observer generates correct labels ──
       Expected `result` to equal "observe event <anonymous>".
       Differences:
       `actual`:   "observe event fn_name"    
       `expected`: "observe event <anonymous>"
       
       
       [ FAIL 2 | WARN 0 | SKIP 44 | PASS 2871 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# signeR (2.16.0)

* GitHub: <https://github.com/TojalLab/signeR>
* Email: <mailto:renan.valieris@accamargo.org.br>

Run `revdepcheck::revdep_details(, "signeR")` for more info

## In both

*   checking whether package ‘signeR’ can be installed ... NOTE
     ```
     Found the following notes/warnings:
       SystemRequirements specified C++14: support has been removed
     See ‘/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00install.out’ for details.
     ```

*   checking C++ specification ... NOTE
     ```
       Obsolete C++14 standard request will be ignored
     ```

*   checking R code for possible problems ... NOTE
     ```
     ...
     ExposureClassifyCV,ANY-character: no visible binding for global
       variable ‘Col’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_learning.R:367-371)
     ExposureClassifyCV,ANY-character: no visible binding for global
       variable ‘Frequency’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_learning.R:367-371)
     ExposureClassifyCV,ANY-character: no visible binding for global
       variable ‘Row’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_learning.R:367-371)
     ExposureCorrelation,SignExp-numeric: no visible binding for global
       variable ‘Feature’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_tests.R:569-575)
     ExposureCorrelation,SignExp-numeric: no visible binding for global
       variable ‘exposure’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_tests.R:569-575)
     ExposureCorrelation,matrix-numeric: no visible binding for global
       variable ‘Feature’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_tests.R:461-467)
     ExposureCorrelation,matrix-numeric: no visible binding for global
       variable ‘exposure’
       (/scratch/henrik/revdep/future/checks/signeR/new/signeR.Rcheck/00_pkg_src/signeR/R/SignExp_tests.R:461-467)
     Undefined global functions or variables:
       . Col Feature Frequency Reference_Allele Row Samples Signatures
       Tumor_Seq_Allele1 Tumor_Seq_Allele2 Variant_Type conf.high conf.low
       estimate exposure fc p.value project sig sig_test term
     ```

*   checking Rd files ... NOTE
     ```
     prepare_Rd: cosmic_data.Rd:91-93: Dropping empty section \details
     prepare_Rd: cosmic_data.Rd:98-100: Dropping empty section \references
     prepare_Rd: cosmic_data.Rd:101-102: Dropping empty section \examples
     prepare_Rd: tcga_similarities.Rd:96-98: Dropping empty section \details
     prepare_Rd: tcga_similarities.Rd:99-101: Dropping empty section \source
     prepare_Rd: tcga_similarities.Rd:102-104: Dropping empty section \references
     prepare_Rd: tcga_similarities.Rd:105-106: Dropping empty section \examples
     prepare_Rd: tcga_tumors.Rd:18-20: Dropping empty section \details
     prepare_Rd: tcga_tumors.Rd:21-23: Dropping empty section \source
     prepare_Rd: tcga_tumors.Rd:24-26: Dropping empty section \references
     prepare_Rd: tcga_tumors.Rd:27-28: Dropping empty section \examples
     ```

*   checking for non-standard things in the check directory ... NOTE
     ```
     Found the following files/directories:
       ‘tmp.pdf’
     ```

# SmoothPLS (0.1.5)

* GitHub: <https://github.com/FrancoisBassac/SmoothPLS>
* Email: <mailto:fr.bassac@gmail.com>
* GitHub mirror: <https://github.com/cran/SmoothPLS>

Run `revdepcheck::revdep_details(, "SmoothPLS")` for more info

## In both

*   checking tests ...
     ```
     ...
     Complete output:
       > # This file is part of the standard setup for testthat.
       > # It is recommended that you do not modify it.
       > #
       > # Where should you do additional test configuration?
       > # Learn more about the roles of various files in:
       > # * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
       > # * https://testthat.r-lib.org/articles/special-files.html
       > 
       > library(testthat)
       > library(SmoothPLS)
       > 
       > test_check("SmoothPLS")
       Saving _problems/test-lambda-90.R
       [ FAIL 1 | WARN 6 | SKIP 0 | PASS 69 ]
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test-lambda.R:82:3'): evaluate_lambda sensitivity to integration parameters ──
       Expected `evaluate_lambda(...)` to run silently.
       Actual noise: warnings.
       
       [ FAIL 1 | WARN 6 | SKIP 0 | PASS 69 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# SpaDES.core (3.3.0)

* GitHub: <https://github.com/PredictiveEcology/SpaDES.core>
* Email: <mailto:eliot.mcintire@canada.ca>
* GitHub mirror: <https://github.com/cran/SpaDES.core>

Run `revdepcheck::revdep_details(, "SpaDES.core")` for more info

## In both

*   checking for non-standard things in the check directory ... NOTE
     ```
     Found the following files/directories:
       ‘pak’
     ```

# sparrpowR (0.2.9)

* GitHub: <https://github.com/machiela-lab/sparrpowR>
* Email: <mailto:ian.buller@alumni.emory.edu>
* GitHub mirror: <https://github.com/cran/sparrpowR>

Run `revdepcheck::revdep_details(, "sparrpowR")` for more info

## In both

*   checking whether package ‘sparrpowR’ can be installed ... WARNING
     ```
     Found the following significant warnings:
       Warning: no DISPLAY variable so Tk is not available
     See ‘/scratch/henrik/revdep/future/checks/sparrpowR/new/sparrpowR.Rcheck/00install.out’ for details.
     ```

# sperrorest (3.0.5)

* GitHub: <https://github.com/giscience-fsu/sperrorest>
* Email: <mailto:alexander.brenning@uni-jena.de>
* GitHub mirror: <https://github.com/cran/sperrorest>

Run `revdepcheck::revdep_details(, "sperrorest")` for more info

## In both

*   checking Rd files ... NOTE
     ```
     ...
            |                                          ^
     checkRd: (-1) partition_kmeans.Rd:41: Lost braces; missing escapes or markup?
         41 | if \code{TRUE} (used internally by other {sperrorest} functions), return a
            |                                          ^
     checkRd: (-1) partition_tiles.Rd:78: Lost braces; missing escapes or markup?
         78 | if \code{TRUE} (used internally by other {sperrorest} functions), return a
            |                                          ^
     checkRd: (-1) sperrorest.Rd:55: Lost braces; missing escapes or markup?
         55 | \code{formula} and \code{data} argument, which are provided by {sperrorest})}
            |                                                                ^
     checkRd: (-1) sperrorest.Rd:63: Lost braces; missing escapes or markup?
         63 | {sperrorest}).}
            | ^
     checkRd: (-1) sperrorest.Rd:135: Lost braces; missing escapes or markup?
        135 | A list (object of class {sperrorest}) with (up to) six components:
            |                         ^
     checkRd: (-1) sperrorest.Rd:148: Lost braces; missing escapes or markup?
        148 | information about the {sperrorest} package version
            |                       ^
     checkRd: (-1) summary.sperroresterror.Rd:5: Lost braces; missing escapes or markup?
          5 | \title{Summarize error statistics obtained by {sperrorest}}
            |                                               ^
     checkRd: (-1) summary.sperrorestimportance.Rd:5: Lost braces; missing escapes or markup?
          5 | \title{Summarize variable importance statistics obtained by {sperrorest}}
            |                                                             ^
     ```

# sRACIPE (2.6.0)

* GitHub: <https://github.com/lusystemsbio/sRACIPE>
* Email: <mailto:m.lu@northeastern.edu>

Run `revdepcheck::revdep_details(, "sRACIPE")` for more info

## In both

*   checking C++ specification ... NOTE
     ```
       Obsolete C++11 standard request will be ignored
     ```

*   checking DESCRIPTION meta-information ... NOTE
     ```
     License stub is invalid DCF.
     ```

*   checking R code for possible problems ... NOTE
     ```
     sracipeConvergeDist,RacipeSE: no visible global function definition for
       ‘polygon’
       (/scratch/henrik/revdep/future/checks/sRACIPE/new/sRACIPE.Rcheck/00_pkg_src/sRACIPE/R/methods.R:1085-1087)
     Undefined global functions or variables:
       polygon
     Consider adding
       importFrom("graphics", "polygon")
     to your NAMESPACE file.
     ```

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) sracipeHeatmapSimilarity.Rd:31: Lost braces
         31 | If clusterCut is missing, hierarchical clustering using /code{ward.D2}
            |                                                              ^
     checkRd: (-1) sracipeHeatmapSimilarity.Rd:32: Lost braces
         32 | and /code{distance  = (1-cor(x, method = "spear"))/2} will be used to 
            |          ^
     ```

# survstan (0.0.7.1)

* GitHub: <https://github.com/fndemarqui/survstan>
* Email: <mailto:fndemarqui@est.ufmg.br>
* GitHub mirror: <https://github.com/cran/survstan>

Run `revdepcheck::revdep_details(, "survstan")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘RcppParallel’ ‘rstantools’
       All declared Imports should be used.
     ```

# UniCensorEM (0.1.0)

* Email: <mailto:shikhar1093tyagi@gmail.com>
* GitHub mirror: <https://github.com/cran/UniCensorEM>

Run `revdepcheck::revdep_details(, "UniCensorEM")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘grDevices’ ‘methods’ ‘utils’
       All declared Imports should be used.
     ```

# vmeasur (0.1.4)

* Email: <mailto:jhuc964@aucklanduni.ac.nz>
* GitHub mirror: <https://github.com/cran/vmeasur>

Run `revdepcheck::revdep_details(, "vmeasur")` for more info

## In both

*   checking whether package ‘vmeasur’ can be installed ... WARNING
     ```
     Found the following significant warnings:
       Warning: no DISPLAY variable so Tk is not available
     See ‘/scratch/henrik/revdep/future/checks/vmeasur/new/vmeasur.Rcheck/00install.out’ for details.
     ```

