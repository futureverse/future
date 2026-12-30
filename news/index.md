# Changelog

## Version (development version)

### Significant Changes

- Parallel random number generation may produce different random numbers
  than with previous versions of **future** for the same
  [`set.seed()`](https://rdrr.io/r/base/Random.html), but only if the
  main R session uses `RNGkind("L'Ecuyer-CMRG")` together with a
  non-default `normal.kind`,
  e.g. `RNGkind("L'Ecuyer-CMRG", normal.kind = "Box-Muller")`. This
  affects, for instance, `lapply(...) |> futurize(rng = TRUE)`. It is a
  side effect of fixing `future(..., seed = TRUE)`, which gave an error
  for non-default `normal.kind` settings. Results are the same as before
  with the default `normal.kind`.

### New Features

- If one or more packages that a future needs are not installed on the
  parallel worker, then the error message now lists all of them.
  Previously, only the first one was reported.

### Bug Fixes

#### Random Number Generation

- If a future changed the methods for generating normal random numbers
  or for sampling, e.g. `RNGkind(sample.kind = "Rounding")`, they were
  not always reset afterward. This could affect the random numbers
  produced by later futures on the same parallel worker, and, with
  `sequential`, in the main R session.

- `future(..., seed = TRUE)` and `future(..., seed = <integer>)` gave a
  `FutureLaunchError`, if the method for generating normal random
  numbers had been changed in the main R session, e.g.
  `RNGkind(normal.kind = "Box-Muller")`. Now the future uses the same
  method as the main R session.

#### Values, Output, and Conditions

- `value(..., drop = TRUE)` on a list of futures dropped also futures
  that failed, which meant they could not be reset and relaunched. Now
  they are kept, as when calling
  [`value()`](https://future.futureverse.org/reference/value.md) on a
  single future.

- [`value()`](https://future.futureverse.org/reference/value.md) on a
  list of futures could relay standard output and conditions in the
  wrong order when one of the futures failed and an earlier one was
  still running. It could also lose the output of futures that had
  completed, if a parallel worker crashed.

- [`value()`](https://future.futureverse.org/reference/value.md) and
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) on
  a list of futures could relay standard output and conditions later
  than necessary. This happened when several resolved futures were
  waiting for an earlier one to be resolved, and, for
  [`resolve()`](https://future.futureverse.org/reference/resolve.md),
  when an earlier future had been dropped using
  `value(..., drop = TRUE)`.

- [`value()`](https://future.futureverse.org/reference/value.md) on an
  environment with future assignments (`%<-%`) forced the futures one by
  one. If one of them failed, the other, still running futures were
  therefore not canceled, as is done for lists. Now
  [`value()`](https://future.futureverse.org/reference/value.md) on an
  environment behaves like
  [`value()`](https://future.futureverse.org/reference/value.md) on a
  list of futures.

- If a future failed,
  [`value()`](https://future.futureverse.org/reference/value.md) gave a
  misuse error instead of the error that made the future fail, if there
  was also a misuse and, for instance, R option
  `future.connections.onMisuse` was `"error"`.

- Calling [`value()`](https://future.futureverse.org/reference/value.md)
  more than once on a future that misused the global environment,
  connections, or graphics devices, or that returned a non-exportable
  object, gave one more warning each time. Calling
  [`value()`](https://future.futureverse.org/reference/value.md) once on
  a list of futures gave the same warning twice.

- If a future failed to launch (e.g. because all workers were busy until
  the timeout was reached), then the first call to
  [`value()`](https://future.futureverse.org/reference/value.md) gave an
  informative error, whereas following ones did not.

- [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  on a lazy `sequential` future gave an error, instead of returning
  `TRUE`, if the future had been canceled after it was resolved, or if
  it had failed to launch.

- `sequential` and `multicore` futures still relayed
  `immediateCondition`s live even when immediate relaying was disabled
  via
  `conditions = structure(..., immediateConditionClasses = character(0L))`.

#### Canceling and Resetting Futures

- Canceled futures, and futures whose parallel worker had crashed or
  been killed, were silently reset to lazy futures if another future
  needed their worker. If this happened, calling
  [`value()`](https://future.futureverse.org/reference/value.md) on such
  a future would result in it being relaunched.

- [`result()`](https://future.futureverse.org/reference/result.md) on a
  canceled cluster future (e.g. `multisession` or `cluster`) whose
  worker still produced a `FutureResult` (e.g.
  `cancel(f, interrupt = FALSE)` or after already collecting the result)
  returned the `FutureResult` instead of signaling a
  `FutureCanceledError`.

- [`reset()`](https://future.futureverse.org/reference/reset.md) on a
  canceled future did not release its parallel worker, which caused
  later futures to fail to launch, or to block, and
  [`plan()`](https://future.futureverse.org/reference/plan.md) to fail.
  Now [`reset()`](https://future.futureverse.org/reference/reset.md)
  waits until the worker is done with the canceled future, before
  resetting it.

- [`reset()`](https://future.futureverse.org/reference/reset.md) on a
  future that had been dropped using `value(..., drop = TRUE)` did not
  produce a `FutureDroppedError`. Instead, it returned a future with a
  `NULL` value.

#### Globals and Packages

- Subsetting a `FutureGlobals` object with known total size kept the
  size of the full set. This could result in an error on too large
  globals, when limited by R option `future.globals.maxSize`, although
  the subset was small enough.

- Globals that need a package that is loaded, but not attached, in the
  main R session did not cause that package to be loaded on the parallel
  worker. For example, if `m <- Matrix::Matrix(1:4, nrow = 2)` was
  created without calling
  [`library(Matrix)`](https://codeberg.org/jaganmn/Matrix), then
  `m[1, 1]` in a future gave an error and `dim(m)` incorrectly gave
  `NULL`. Now such packages are loaded, but not attached, on the worker,
  if installed there.

- Globals listed in attribute `ignore`,
  e.g. `globals = structure(TRUE, ignore = "f")`, are no longer searched
  for. As a consequence, globals used only by an ignored function are no
  longer collected.

#### Future Plans

- Restoring a previously used `cluster` or `multisession` plan, e.g.
  `oplan <- plan(sequential); plan(oplan)`, would leave its parallel
  workers running, and their connections open, when later changing to
  another plan.

- [`plan()`](https://future.futureverse.org/reference/plan.md) would
  fail to switch to another future backend, and leave the parallel
  workers running, if polling one of the active futures gave an error,
  e.g. if a warning was relayed immediately from a parallel worker while
  R option `warn` was 2.

- `plan(multicore, workers = 1, ...)` ignored argument
  `maxSizeOfObjects` and `plan(multisession, workers = 1, ...)` ignored
  argument `interrupts`.

- `%plan%` did not find a strategy, or arguments to
  [`tweak()`](https://future.futureverse.org/reference/plan.md),
  specified via variables in the calling function or
  [`local()`](https://rdrr.io/r/base/eval.html), e.g.
  `x %<-% 42 %plan% my_plan`, unless they were also available in the
  global environment.

- Tweaking an already tweaked future strategy, e.g.
  `tweak(tweak(multicore, workers = 2), gc = TRUE)`, added class
  `tweaked` twice, which prevented
  [`plan()`](https://future.futureverse.org/reference/plan.md) from
  recognizing the strategy when checking if `multicore` is supported.

- [`all.equal()`](https://rspatial.github.io/terra/reference/all.equal.html)
  for `future` strategies used internally by
  [`plan()`](https://future.futureverse.org/reference/plan.md) could
  trigger a `node stack overflow` error due to a bug in
  [`base::all.equal.function()`](https://rdrr.io/r/base/all.equal.html)
  in R (\>= 4.1.0 && \<= 4.5.3).

#### Backends and Parallel Workers

- Errors from futures that failed to launch reported on the future as
  `<unnamed>` with most backends, although it had a label. Now they
  specify the label and the ID of the future, regardless of backend.

- Calling
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  or [`value()`](https://future.futureverse.org/reference/value.md) on a
  `cluster` or a `multisession` future whose backend had since been shut
  down, e.g. by a new
  [`plan()`](https://future.futureverse.org/reference/plan.md), could
  close a connection that belonged to someone else.

- Creating a future when all parallel workers were busy could give a
  `TIMEOUT: All ... are still occupied` error, although a worker was
  freed at the very last moment before the timeout, as given by R option
  `future.wait.timeout`.

- [`value()`](https://future.futureverse.org/reference/value.md) on a
  `multicore` future whose parallel worker had just terminated abruptly
  would sometimes signal a plain `FutureError` instead of a
  `FutureInterruptError`. It would also not release the worker.

- [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  for `multicore` gave an error, instead of returning zero, if there
  were more forked processes running than workers, e.g. when using
  [`parallel::mcparallel()`](https://rdrr.io/r/parallel/mcparallel.html)
  while there were active `multicore` futures.

- The total runtime of futures reported when printing a future backend
  was lost, if one of the futures had a missing start or finish time.

- [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  resulted in
  `formal argument "seed" matched by multiple actual arguments` errors,
  if the same option was specified both as an argument and via, for
  instance, `%seed%`.

#### Miscellaneous

- `futureOf(var, mustExist = FALSE, default = ...)` ignored argument
  `default` and always returned `NA` when there was no such future.

- [`futureSessionInfo()`](https://future.futureverse.org/reference/futureSessionInfo.md)
  gave an error when R option `future.plan` was set to a future
  function, e.g. `options(future.plan = sequential)`.

- [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  on a future journal gave an error if one of the futures was not
  evaluated, e.g. canceled. It could also report incorrect walltimes if
  the events were not ordered by future.

- `journal()` on a list of futures ignored argument `baseline`, and gave
  an error for an empty list.

### Deprecated and Defunct

- Argument `earlySignal` of
  [`future()`](https://future.futureverse.org/reference/future.md),
  [`futureAssign()`](https://future.futureverse.org/reference/futureAssign.md),
  [`futureCall()`](https://future.futureverse.org/reference/future.md),
  [`plan()`](https://future.futureverse.org/reference/plan.md), and
  [`tweak()`](https://future.futureverse.org/reference/plan.md) is now
  ignored with a deprecation warning.

## Version 1.83.0

CRAN release: 2026-12-05

### New Features

- Long future errors and warnings outputted by R’s default error and
  warning handlers are now truncated at R’s maximum 8170, instead of
  `getOption("warning.length")`, characters. Previously, valuable
  information could be dropped from long error messages.

- Printing a future backend now lists its arguments under a single
  `Arguments:` entry, instead of one `Argument ...` entry per argument.

### Performance

- Cluster-based futures (e.g. `multisession`) no longer make a separate,
  blocking round-trip to the worker to erase its global environment
  before each future is launched. Instead, the global environment is
  erased on the parallel worker right before and after the future has
  been evaluated.

- `plan(cluster)` no longer calls
  [`gc()`](https://rdrr.io/r/base/gc.html) on the parallel worker after
  each future, which was a regression since **future** 1.76.0.

### Documentation

- Document that `%<-%` on a list environment (‘listenv’) can only assign
  to a single element, and that assigning to multiple elements,
  e.g. `x[1, ] %<-% 1:2`, is not supported.

- Add **hdf5r** and **rhdf5** to the ‘Non-Exportable Objects’ vignette.

### Bug Fixes

- If [`plan()`](https://future.futureverse.org/reference/plan.md) fails
  to initiate the new backend, it did not reset to the default
  `sequential` plan.

- Option `future.plan.disallow` was bypassed when a disallowed strategy
  was tweaked, e.g. `plan(multisession, workers = 2)` with
  `options(future.plan.disallow = "multisession")`.

- [`tweak()`](https://future.futureverse.org/reference/plan.md), and
  therefore
  [`plan()`](https://future.futureverse.org/reference/plan.md), ignored
  the `tweakable` and `untweakable` attributes of a future strategy if
  its package was not attached. For example,
  `plan(future.batchtools::batchtools_custom, cluster.functions = cf)`
  would produce a warning on “Detected 1 unknown future arguments:
  ‘cluster.functions’”, unless **future.batchtools** was attached.

- Tweaking a future strategy argument to `NULL` (e.g.
  `plan(multisession, rscript_libs = NULL)`) was silently dropped by
  `makeFutureBackend()`.

- `plan(cluster)` defaulted to `gc = TRUE` (instead of `gc = FALSE`),
  causing [`gc()`](https://rdrr.io/r/base/gc.html) to be called on the
  parallel worker for every future. This regression was introduced in
  **future** 1.76.0 (2026-09-23).

- `with(plan(...), expr, envir = env)` evaluated `expr` in the caller’s
  frame instead of `env`, and double-evaluated quoted expressions.

- Printing [`plan()`](https://future.futureverse.org/reference/plan.md)
  for backends without a `workers` argument, e.g. `sequential`, would
  report a non-existing `workers = "<NULL>"` argument. Also, simplified
  `workers` values, e.g. `workers = <Socket cluster with ...>`, are no
  longer displayed as quoted strings.

- [`print()`](https://rdrr.io/r/base/print.html) for
  `ClusterFutureBackend` with `validate = TRUE` failed with an error
  when it could not be determined whether a cluster worker was alive
  (`isNodeAlive()` returning `NA`).

- [`getGlobalsAndPackages()`](https://future.futureverse.org/reference/getGlobalsAndPackages.md)
  could falsely drop an unexported package object from `globals` if
  another attached package further down the search path exported a
  symbol with the same name.

- [`validateFutureGlobals()`](https://future.futureverse.org/reference/FutureBackend-class.md)
  for `FutureBackend` failed with `argument is of length zero` when
  `maxSizeOfObjects` was finite and `globals` lacked a `"total_size"`
  attribute.

- Captured conditions were not muffled during evaluation when
  `immediateConditionClasses` was empty.

- `evalFuture()` could silently abort a future and return `NULL` when
  two or more `immediateConditionHandlers` were registered and a
  condition did not match the first handler.

- `evalFuture()` silently ignored `interrupt` conditions and returned
  `value = NULL` when `conditions` did not include `"interrupt"` or
  `"condition"`.

- A future that produced a run-time error, or was interrupted, when R
  option `future.connections.onMisuse` was set to `"ignore"`, would fail
  with a `FutureLaunchError` on “object ‘…future.connections’ not
  found”, instead of relaying the original error.

- Internal `is_valid_random_seed()` could change the RNG kind, e.g. from
  `"Mersenne-Twister"` to `"L'Ecuyer-CMRG"`, when validating a seed
  while there was no `.Random.seed` in the global environment.

- `immediateCondition` conditions were never relayed for future backends
  that do not relay such conditions as soon as possible,
  e.g. [`future.mirai::mirai_cluster`](https://future.mirai.futureverse.org/reference/mirai_cluster.html)
  and `cluster` with R option `future.psock.relay.immediate = FALSE`.
  Now they are relayed by
  [`value()`](https://future.futureverse.org/reference/value.md), but
  only once.

- On MS Windows, when relaying captured standard output with non-ASCII
  symbols from a parallel worker that does not support capturing UTF-8,
  backslashes in the output were interpreted as escape sequences,
  e.g. `C:\temp\new` was outputted with a TAB and a newline. Backslash
  sequences that are not valid escape sequences, e.g. `C:\Users`,
  resulted in non-ASCII symbols not being restored.

- [`value()`](https://future.futureverse.org/reference/value.md) on a
  list with `recursive = TRUE` (or `recursive >= 1`) relayed stdout and
  conditions twice for `Future` elements and signaled a
  `FutureDroppedError` when `drop = TRUE`.

- [`value()`](https://future.futureverse.org/reference/value.md) on a
  list relayed stdout and warnings of a failing future twice before
  signaling its error.

- [`resolve()`](https://future.futureverse.org/reference/resolve.md) on
  a `list`, `environment`, or `listenv` with `recursive >= 1` (or
  `recursive = TRUE`) relayed stdout and conditions twice for `Future`
  elements. Also,
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) on
  a `Future` ignored `force = FALSE` and always re-relayed stdout and
  conditions.

- [`value()`](https://future.futureverse.org/reference/value.md) and
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) on
  a list, an environment, or a list environment could relay standard
  output and conditions of futures out of order, if the container also
  held non-future elements, e.g. `value(list(f1, f2, 3))` could relay
  the output of `f2` before that of `f1`.

- [`resolve()`](https://future.futureverse.org/reference/resolve.md) and
  [`value()`](https://future.futureverse.org/reference/value.md) on a
  `list` or `listenv` failed when `idxs` was a logical vector.

- `resolve(x, idxs = idxs)` ignored argument `idxs` when `x` was an
  environment or a list environment, resulting in all elements being
  resolved, instead of only the ones selected.

- [`reset()`](https://future.futureverse.org/reference/reset.md) and
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  on an `environment` containing hidden variables threw an error
  (`'names' attribute [...] must be the same length as the vector [...]`).

- [`cancel()`](https://future.futureverse.org/reference/cancel.md) on a
  `listenv` or `environment` evaluated `%<-%` future assignments
  (promises) instead of canceling them, and returned a `list` instead of
  returning the input container invisibly.
  [`cancel()`](https://future.futureverse.org/reference/cancel.md) on a
  `list` with attributes (e.g. a list-matrix) also dropped attributes on
  its return value.

- [`result()`](https://future.futureverse.org/reference/result.md) for
  the base `Future` class could enter infinite recursion if result
  collections had already been collected.

- Internal `FutureRegistry` failed with a “Cannot reset a running
  future” error when collecting a future whose backend signaled a
  `FutureError` or `FutureInterruptError` without first updating the
  future’s state from `"submitted"` or `"running"`.

- `MulticoreFuture` could leak a worker slot in the internal future
  registry (and break subsequent queries) if
  [`parallel::mcparallel()`](https://rdrr.io/r/parallel/mcparallel.html)
  failed to launch the forked process.

- [`result()`](https://future.futureverse.org/reference/result.md) for
  `multicore` futures did not remove the future from the internal
  `FutureRegistry` when a `FutureLaunchError` or `FutureInterruptError`
  was returned from the worker, leaking a worker slot in
  [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md).

- A `cluster` or `multisession` future that failed to launch would
  occupy a worker slot in
  [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  indefinitely, if
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  was called before
  [`value()`](https://future.futureverse.org/reference/value.md), or if
  [`value()`](https://future.futureverse.org/reference/value.md) was
  called on a list of futures.

- Querying
  [`value()`](https://future.futureverse.org/reference/value.md) or
  [`result()`](https://future.futureverse.org/reference/result.md) on a
  `MulticoreFuture` after shutting down the backend (e.g. via
  `plan(sequential)`) failed with an internal error
  (`MulticoreFuture not registered`).

- Calling
  [`result()`](https://future.futureverse.org/reference/result.md) on a
  canceled `MulticoreFuture` could signal a `FutureInterruptError`
  instead of a `FutureCanceledError`, or return a `FutureResult` instead
  of discarding it and signaling a `FutureCanceledError`.

- With journaling enabled (`options(future.journal = TRUE)`), querying
  [`value()`](https://future.futureverse.org/reference/value.md) or
  [`result()`](https://future.futureverse.org/reference/result.md) on a
  canceled or interrupted future failed in `journal()` and masked the
  `FutureCanceledError` / `FutureInterruptError`.

- [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  on a `FutureJournal` produced incorrect `walltime`, `evaluate_ratio`,
  and `overhead_ratio` values for futures lasting longer than 60
  seconds.

- Calling `clusterEvalQ()` with a non-supported expression on a
  [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  cluster produced a warning, instead of an error as documented.

- Calling `clusterCall()` at the top level on a
  [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  cluster threw an error
  (`attempt to select less than one element in integerOneIndex`).

- Calling `clusterExport()` on a
  [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  cluster silently dropped variables whose value was `NULL`.

### Deprecated and Defunct

- Remove internal R option `future.Future.envir.keep`, which was a
  temporary workaround in **future** 1.69.0 for packages that still
  relied on the internal future field `envir`.

- Setting R option `future.globals.keepWhere` to `FALSE` is now
  deprecated and produces a deprecation warning. The default has been
  `TRUE` since **future** 1.49.0 \[2025-05-08\].

## Version 1.82.0

CRAN release: 2026-11-02

This is another rollout of several towards a near-future major release.
This has been made possible due to a multi-year effort of internal
re-designs, work with package maintainers, release, and repeat. This
release focuses on cancellation of futures.

### Significant Changes

- [`cancel()`](https://future.futureverse.org/reference/cancel.md) now
  also cancels lazy futures, which invalidates them.

- `digest` is no longer a hard dependency. The package now uses
  `tools::md5sum(bytes = ...)`, which is available in R (\>= 4.5.0), to
  generate unique IDs for R objects. For older versions of R, it uses
  `tools::md5sum(files = ...)` via a temporary file, which does not add
  much overhead because these internal IDs are not generated frequently.
  For the time being,
  [`digest::digest()`](https://eddelbuettel.github.io/digest/man/digest.html)
  is still used for older versions of R, if **digest** is installed.

### Performance

- [`resolve()`](https://future.futureverse.org/reference/resolve.md) on
  lists of globals now uses less memory, which reduces the overhead of
  nested **future.apply** and **furrr** calls.

### Bug Fixes

- If `value(<list>)` detected one of the futures produced an error, the
  default is to cancel the remaining future and the resignal the
  captured error. When that happened, it would incorrectly cancel also
  the failed future and any already resolved futures, resulting in them
  also being invalidated.

- `value(<list>)` would leave the remaining futures running, instead of
  canceling them, if a lazy future failed to launch.

- Contrary to `value(<Future>)`, `value(<list>)` would throw an error
  for a future whose value is an error condition.

- [`cancel()`](https://future.futureverse.org/reference/cancel.md)
  ignored lazy futures, so
  [`value()`](https://future.futureverse.org/reference/value.md) on a
  canceled lazy future would launch the future and return its value.
  Canceling a lazy future now invalidates it.

- [`value()`](https://future.futureverse.org/reference/value.md) on a
  canceled sequential future or a canceled cluster future with
  interrupts disabled (default), returned the value, instead of
  signaling a `FutureCanceledError`.

- [`value()`](https://future.futureverse.org/reference/value.md) on a
  future that was canceled with
  [`cancel()`](https://future.futureverse.org/reference/cancel.md) and
  interrupted could signal a `FutureInterruptError` instead of a
  `FutureCanceledError`, e.g. for ‘multicore’ futures.

- `futureCall(FUN, globals = <character>)` did not look the globals in
  the calling environment (`envir`), as
  [`future()`](https://future.futureverse.org/reference/future.md) does,
  plus non-found globals were silently dropped. Non-existing globals now
  produce an error.

- [`futureCall()`](https://future.futureverse.org/reference/future.md)
  would evaluate language objects (e.g. call, symbol, formula, …) part
  of argument `args`, instead of passing them as-is to `FUN`.

- A cluster created by
  [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  would evaluate language objects (e.g. call, symbol, formula, …) passed
  via `parLapply()`, `clusterCall()`, and friends, instead of passing
  them as-is.

- `value(<list>, reduce = ..., inorder = FALSE)` ignored attribute
  `init` of `reduce`.

- `value(<list>, stdout = FALSE, inorder = FALSE)` and
  `value(<list>, signal = FALSE, inorder = FALSE)` ignored arguments
  `stdout` and `signal` when `inorder` was FALSE.

- When launching a ‘cluster’ or ‘multisession’ future timed out while
  waiting for an available worker, it would produce an obscure error
  instead of an informative timeout error.

- Waiting for an available ‘multicore’, ‘multisession’, and ‘cluster’
  worker with a timeout greater than 60 seconds could take much longer
  than that.

- The pre-created cluster `cl` set via `plan(cluster, workers = cl)`,
  would mistakenly be shut down by `plan(sequential)`, if one of the
  workers crashed and was relaunched.

- When one of the futures produced an error, `value(<list>)` would
  launch any lazy futures, wait for them to finish, before signaling the
  error.

- `value(<list>, drop = TRUE, inorder = TRUE)` lost stdout and
  conditions of futures resolved out of order.

- `value(<list>)` would neither cancel nor resolve the remaining futures
  when one produced an error (`inorder = FALSE`) or was interrupted
  (`inorder = TRUE`). With `inorder = FALSE`, an interrupt was not even
  signaled.

- Environment variable `R_FUTURE_RELAY_IMMEDIATE` was parsed as a
  logical flag instead of as a comma-separated string.

## Version 1.80.0

CRAN release: 2026-10-16

### Significant Changes

- Memory use on parallel workers has gone down significantly in some
  cases. A side effect is also significantly faster processing in those
  cases. This improvement has an immediate effect on several
  **future.apply** functions: `future_lapply()`, `future_sapply()`,
  `future_apply()`, `future_tapply()`, `future_by()`, `future_Filter()`,
  `future_eapply()`, `future_mapply()`, and `future_Map()`.

### Bug Fixes

- `cluster` and `multisession` futures could leave a stray, unclosed
  worker connection behind if a worker was relaunched. This would
  eventually result in warnings on “closing unused connection” when the
  garbage collector ran.

- Explicitly specifying globals as a character vector via attributes
  `add` or `ignore` would be ignored silently,
  e.g. `globals = structure(c("a", "b"), add = "c")`.

- A future that uses a global `...` together with a global
  `...future.FUN()` function, which is what **future.apply** uses, could
  fail with “cycles in parent chains are not allowed”. In R (\< 4.5.0),
  it ended up in an infinite loop. This bug was introduced in **future**
  1.40.0 (2025-04-10).

- A sequential future that uses a global `...` together with a global
  `...future.FUN()` function, which is what **future.apply** uses, could
  permanently change the parent of the function’s environment, if that
  environment inherits from the global environment. This bug was
  introduced in **future** 1.40.0 (2025-04-10).

- `makeClusterFuture(globals = ...)` would result in an future
  evaluation error.

- Futures failed on R (\< 4.0.0). This bug was introduced in **future**
  1.68.0 (2025-11-17).

- Globals identified automatically (the default) could carry extra,
  unneeded load that was exported to the parallel workers. This could
  result in significant overhead in both total memory use and total
  processing time. This affected **future** (\< 1.22.0) \[before
  2021-08-11\] and **future** (\>= 1.49.0 & \<= 1.76.0) \[2025-05-08 –
  2026-09-24\].

## Version 1.76.0

CRAN release: 2026-09-24

### New Features

- [`parallel::clusterEvalQ()`](https://rdrr.io/r/parallel/clusterApply.html)
  on a
  [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  used to be produce an error, because one cannot assume that future
  clusters have persistent workers. That is now relaxed when the
  expression only attaches packages,
  e.g. `clusterEvalQ(cl, library(pkg))`,
  `clusterEvalQ(cl, { library(pkg1); library(pkg2) })`, and
  `clusterEvalQ(cl, library(pkg, character.only = TRUE))`. Such packages
  are recorded and attached by all futures when launched. Other types of
  expressions are still not supported and produce errors.

### Bug Fixes

- A future failed with “cannot change working directory” if the current
  working directory could not be entered (some file systems might not
  allow it). This was a regression bug introduced in **future** 1.40.0
  (2025-04-10).

- Using the deprecated argument `gc = TRUE` in
  [`future()`](https://future.futureverse.org/reference/future.md) would
  crash `multisession` or `cluster` backends due to an internal error
  passing unused arguments (`verbose = FALSE`, `reset = FALSE`) to
  [`gc()`](https://rdrr.io/r/base/gc.html).

## Version 1.75.0

CRAN release: 2026-07-20

### Significant Changes

- Changed the package license to permissive Apache License (\>= 2).

### New Features

- [`print()`](https://rdrr.io/r/base/print.html) for `Future` objects
  now reports on parallelization efficiency when journaling is enabled
  via `options(future.journal = TRUE)`. The roundtrip is reported as
  “active” time (overhead + evaluation), with wallclock and idle time
  shown separately.

- [`summary()`](https://rspatial.github.io/terra/reference/summary.html)
  on individual a `FutureJournal` objects and on a `FutureJournalList`
  list of them now reports on parallelization metrics, including total
  speedup and total efficiency.

- [`all.equal()`](https://rspatial.github.io/terra/reference/all.equal.html)
  for `future` now returns `"Not both functions"` when comparing against
  a non-function. Similarly, `"Not both lists"` is returned when
  comparing a `FutureStrategyList` object against a not list object.

### Bug Fixes

- `value(..., idxs)` on a `listenv` of futures produced an “cannot
  unclass an environment” error.

- The default for R option `future.globals.maxSize` is now `+Inf`
  everywhere. It was still 500 MiB is some cases,
  e.g. [`futureCall()`](https://future.futureverse.org/reference/future.md)
  had a limit although
  [`future()`](https://future.futureverse.org/reference/future.md) did
  not.

- On MS Windows, a future startup script specified by environment
  variable `R_FUTURE_STARTUP_SCRIPT` was silently ignored due to a bug
  in parsing the value.

- Conditions relayed via the file system could produce an error when
  relayed if a condition file was corrupt. Now such conditions are
  silently ignored as intended.

- [`all.equal()`](https://rspatial.github.io/terra/reference/all.equal.html)
  for `FutureStrategyList` would throw an error if the object checked
  against was not a list.

- The framework asserts that future result belong to the correct future.
  The never-happening, internal assert error when that would not be the
  case would result in an unrelated `subscript out of bounds` error.

- `plan(cluster, ...)` and `plan(multisession, ...)` warned about
  “unknown future arguments” for
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  arguments, e.g. `rscript`, `homogeneous`, `port`, and `autoStop`,
  although they are supported.

## Version 1.70.0

CRAN release: 2026-03-14

### Significant Changes

- The package has been using a secondary “deep-first-search” algorithm
  for identifying global variables needed by a future since **future**
  1.49.0 (2025-05-08), in addition to the ordinary “ordered” algorithm
  that has been in place since **future** 0.9.0 (2015-12-11). In this
  release, after having done thorough testing, we are making the
  deep-first-search algorithm the default and the only search algorithm.
  This will lower the overhead of finding globals. If someone is
  experiencing issues from this update, it will be possible for the time
  being to switch back to the old behavior via an R option - see
  [`help("future.options", package = "future")`](https://future.futureverse.org/reference/zzz-future.options.md)
  for how to do this.

### Bug Fixes

- The search for globals would not fall back to the “ordered” algorithm
  as intended when “deep-first-search” failed.

- Globals found to be non-resolved futures were not automatically
  resolved with `options(future.globals.resolve = TRUE)`.

- Cancellation of ‘multisession’ futures could produce a warning on “In
  .Internal(gc(verbose, reset, full)) : closing unused connection 3
  (\<-localhost:11825)”.

## Version 1.69.0

CRAN release: 2026-01-16

### Significant Changes

- Removed generic function `as.cluster()`, which has been re-exported
  from the **parallelly** package since 2020. If needed, please use it
  from the **parallelly** package instead.

### New Features

- Add [`conditionMessage()`](https://rdrr.io/r/base/conditions.html) for
  `FutureCondition`, which appends metadata information to the original
  message.

- Add more metadata to `FutureCondition` objects by default, e.g. in
  which session (including UUID, hostname, and PID) and when the
  condition was created.

- [`print()`](https://rdrr.io/r/base/print.html) on a Future outputs a
  description of the current state.

### Bug Fixes

- [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  clusters would not signal errors as other **parallel** clusters.
  Instead they were signaled as-is instantly.

- `future(..., packages = "missing-package")` did not result in an error
  despite requesting a non-installed package. This bug was introduced
  around **future** 1.40.0 (2025-04-10).

- `plan(..., interrupts = ...)` would produce a warning on “Detected 1
  unknown future arguments: ‘interrupts’” for third-party future
  backends.

- `plan(cluster, workers = parallelly::makeClusterSequential())` would
  erase the global environment as soon as a future is launched.

- [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  on a ‘cluster’ future would produce a warning when using a
  `parallelly::makeClusterSequential())` cluster.

### Deprecated and Defunct

- The `cluster` backend now defaults to `earlySignal = FALSE`. This was
  effectively already the case, because of an internal thinko bug.

- Remove arguments `earlySignal` and `gc` from
  [`future()`](https://future.futureverse.org/reference/future.md),
  [`futureAssign()`](https://future.futureverse.org/reference/futureAssign.md),
  and
  [`futureCall()`](https://future.futureverse.org/reference/future.md).
  Attempts to set them produce deprecation warnings. Deprecated also
  hidden argument `local`, which was kept around for legacy reasons.

- Use of `plan(..., earlySignal = ...)` is now deprecated and produces a
  deprecation warning.

- Remove argument `run` from
  [`resolved()`](https://future.futureverse.org/reference/resolved.md).
  Attempts to set it produces a deprecation warning.

- Remove internal future field `envir`.

## Version 1.68.0

CRAN release: 2025-11-17

This is the fifth rollout of several towards a near-future major
release. This has been made possible due to a multi-year effort of
internal re-designs, work with package maintainers, release, and repeat.
This release fixes a few more regressions introduced in **future**
1.40.0 (2025-04-10) and 1.67.0 (2025-07-29).

### Beta Features

- Calling `clusterEvalQ()` on a FutureCluster, introduced in **future**
  1.58.0 (2025-06-05), is now an error by default - it used to be just a
  warning.

### Bug Fixes

- [`result()`](https://future.futureverse.org/reference/result.md) on a
  canceled and interrupted cluster future returned the future instead of
  producing a FutureInterruptError.

- The `cluster` backend failed when used with an `MPIcluster` as created
  by `parallel::makeCluster(..., type = "MPI")`. This bug was introduced
  in **future** 1.40.0 \[2025-04-10\].

- Setting `R_FUTURE_PLAN=multisession` in an .Renviron file, or a shell
  startup script, would result in a “fork bomb” when loading the
  **future** package. This happened because the setup of the future
  backend happened eagerly when the **future** package was loaded
  instead of being deferred to when the first future launched. This
  resulted in new, nested R workers being created recursively, until the
  machine ran out of resources. This bug was introduced in **future**
  1.67.0 \[2025-07-29\].

- `` value(..., reduce = structure(`+`, init = 42)) `` is not supported,
  because `` `+` `` is a primitive function and one must not set
  attributes on primitive functions.
  [`value()`](https://future.futureverse.org/reference/value.md) detects
  this and produces an error suggestion to use
  `reduce = structure("+", init = 42)` instead. The latter still gave
  the same error, which is now fixed.

## Version 1.67.0

CRAN release: 2025-07-29

This is the fourth rollout of several towards a near-future major
release. This has been made possible due to a multi-year effort of
internal re-designs, work with package maintainers, release, and repeat.
This release fixes a few more regressions introduced in **future**
1.40.0 (2025-04-10).

### Significant Changes

- Now argument `workers` for `plan(multisession)` defaults to
  `availableCores(constraints = "connections-16")`. This will make the
  default for `plan(multisession)` work also on computers with a large
  number of CPU cores (e.g. 192 and 256 cores) while leaving 16
  connection slots available for other needs.

- Futures now muffle any `packageStartupMessage` conditions produced
  when pre-loading and pre-attaching packages, e.g. as specified by the
  `packages` argument or those needed by global objects.

### Performance

- The pre-validation of the cluster worker allotted to a future when
  launched was unnecessarily expensive due to a thinko since **future**
  1.40.0 (2025-04-10), e.g. it would take ~0.1-0.2 seconds for a
  multisession future, whereas after the fix it is effectively 0.0
  seconds.

- Calling
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  on a lazy `ClusterFuture` would collect the result for the first
  *resolved* future in order to free up one worker slot. Now this is
  only done if all slots are occupied. The net benefit is that lazy
  cluster futures will be launched faster, unless all workers are busy.

- Cluster and multisession workers initiate more things when created,
  e.g. pre-loading of packages and memoization of available cores.
  Previously, such steps were performed only when the first future was
  evaluated on a worker.

### Bug Fixes

- If a multicore future was terminated abruptly (e.g. via
  [`tools::pskill()`](https://rdrr.io/r/tools/pskill.html) or by the
  operating system), it was not detected as such. Instead it resulted in
  an unexpected error that could not be recovered from. Now it is
  detected and a `FutureInterruptError` is signaled, which can then be
  handled and the future may be
  [`reset()`](https://future.futureverse.org/reference/reset.md).

- Calls to
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  were not registered by FutureJournal.

- Future backend factory was created via the calling environment rather
  than via the namespace environment where it lives.

## Version 1.58.0

CRAN release: 2025-06-05

This is the third rollout of several towards a near-future major release
that I am really excited about. This has been made possible due to a
multi-year effort of internal re-designs, work with package maintainers,
release, and repeat. This release fixes a few regressions introduced in
**future** 1.40.0 (2025-04-10), despite passing [all unit, regression,
and system tests](https://www.futureverse.org/quality.html).

### New Features

- Now futures produce a warning when they detect that the *default*
  graphics device, as defined by R option `"device"`, is opened by, for
  instance, a
  [`plot()`](https://rspatial.github.io/terra/reference/plot.html) call
  without explicitly opening a graphics device. The reason for this
  check is that we rarely want to plot to the *default* graphics device
  in parallel processing, which typically ends up plotting to a
  `Rplots.pdf` file that is local to the parallel worker. If that is
  truly wanted, please open a graphics device explicitly
  (e.g. [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) or
  [`png()`](https://rdrr.io/r/grDevices/png.html)) before plotting.
  Alternatively, explicitly set R option `device` inside the future
  expression.

### Beta Features

- Add
  [`makeClusterFuture()`](https://future.futureverse.org/reference/makeClusterFuture.md)
  for creating a cluster of stateless parallel workers for processing
  via the future framework. This requires R (\>= 4.4.0) \[2024-04-24\].
  Please make sure to read
  [`help("makeClusterFuture", package = "future")`](https://future.futureverse.org/reference/makeClusterFuture.md)
  to learn about potential pitfalls. The plan is to support more corner
  cases in future releases, and when not possible, add more mechanisms
  for detecting non-supported cases and give an informative error.

### Bug Fixes

- Setting `options(warn = 2)` on a parallel worker was ignored -
  warnings were not escalated to errors on the worker, and were instead
  relayed as-is in the parent R session, unless `options(warn = 2)` was
  also set in the parent. Now `options(warn = 2)` on a worker causes
  warnings to be escalated immediately to errors on the worker, which
  therefore also terminates the future.

- [`future()`](https://future.futureverse.org/reference/future.md)
  arguments `stdout` and `conditions` were not applied when packages
  that were specified via argument `packages` were loaded and attached.
  This prevented us from excluding, for instance,
  `packageStartupMessage`:s, causing them to be displayed in sequential
  and multicore processing.

- When using cluster and multisession backends, one could, in some
  cases, end up with warnings on “package may not be available when
  loading” that are produced by
  [`serialize()`](https://rspatial.github.io/terra/reference/serialize.html).
  These types of warnings are now suppressed.

- Now the cluster future backend tries even harder to shut down parallel
  cluster workers when shutting down the backend. If it fails to
  communicate with one or more of the parallel workers, it will now
  close any socket connections that remain open towards such cluster
  nodes.

- The built-in checks for added, removed, or modified graphical devices
  introduced in **future** 1.40.0 (2025-04-10), could produce false
  positives, complaining about “A future expression must close any
  opened devices and must not close devices it did not open. Details: 1
  devices differ: index=2, before=‘NA’, after=’‘“. The problem was that
  it did not prune the empty ’after’ before the check.

- The `multicore` backend did not relay `immediateCondition`:s in a
  near-live fashion, but only when the results of the futures were
  collected.

- The `sequential`, `cluster`, `multisession`, and `multicore` backends
  relayed `immediateCondition`:s, but did not record them properly in
  the future object.

## Version 1.49.0

CRAN release: 2025-05-09

This is the second rollout of three-four major updates, which is now
possible due to a multi-year effort of internal re-designs, work with
package maintainers, release, and repeat. This release fixes two
regressions introduced in **future** 1.40.0 (2025-04-10), despite
passing [all unit, regression, and system
tests](https://www.futureverse.org/quality.html) of the Future API that
we have built up over the years. On the upside, fixing these issues led
to a greatly improved static-code analyzer for automatically finding
global variables in future expressions. Also, with this release, we can
now move on to releasing modern versions of future backends
**future.callr** and **future.mirai** that support interrupting futures
and near-live progress updates using the **progressr** package. In
addition, map-reduce packages such as **future.apply**, **furrr**, and
**doFuture** can be updated to take advantage of early exiting on errors
via cancellation of futures.

### New Features

- [`future()`](https://future.futureverse.org/reference/future.md) does
  a better job in identifying global variables in the future expression.
  This is achieved by the static-code analyzer now walking the abstract
  syntax tree (AST) of the future expression using a strategy that
  better emulates how the R engine identifies global variables at
  run-time.

- Add [`cancel()`](https://future.futureverse.org/reference/cancel.md)
  for canceling one or more futures. By default, it attempts to
  interrupt any running futures. This replaces the `interrupt()` method
  introduced in the previous version, which now has been removed.

- Now [`print()`](https://rdrr.io/r/base/print.html) for `Future` also
  reports on the current state of the future, e.g. ‘created’, ‘running’,
  ‘finished’, and ‘interrupted’.

- Now `print(plan())` reports on the number of created, launched, and
  finished futures since the future backend was set. It also reports on
  the total and average runtime of all finished futures thus far.

### Bug Fixes

- Globals in the environment of an anonymous function were lost since
  v1.40.0 (2025-04-10). This was partly resolved by updates to the
  **future** package and partly by updates to the **globals** package.
  This regression has now been fixed.

- Multisession workers stopped inheriting the R package library path of
  the main R session in v1.40.0 (2025-04-10). This regression has now
  been fixed.

- In rare cases, a future backend might fail to launch a future and at
  the same time fail to handle such errors. That would result in
  hard-to-understand, obscure errors. In case the future backend does
  not detect this itself, such errors are now caught by the package and
  resignaled as informative errors of class `FutureLaunchError`. By
  always handling launch errors, we assure that futures failing to
  launch can always be reset and relaunched again, possibly on an
  alternative backend.

- When a future fails to launch due to issues with the parallel worker,
  querying it with
  [`value()`](https://future.futureverse.org/reference/value.md)
  produces a `FutureLaunchError`. When this happened for `cluster` or
  `multisession` futures,
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  would return FALSE and not TRUE as expected. In addition, the
  `FutureLaunchError` would be lost, resulting in such futures being
  stuck in an unresolved state, and the `FutureLaunchError` error never
  being signaled.

- Shutdown of `cluster` and `multisession` workers could fail if one of
  the workers was already terminated, e.g. interrupted or crashed. Now
  the shutdown of each worker is independent of the others, lowering the
  risk of leaving stray PSOCK workers behind.

- The built-in validation that futures do not leave behind stray
  connections could, in some cases, result in
  `Error in vapply(after, FUN = as.integer, FUN.VALUE = NA_integer_): values must be length 1, but FUN(X[[9]]) result is length 0`
  when there were such stray connections.

### Deprecated and Defunct

- `interrupt()` introduced in previous version has been removed. Use
  [`cancel()`](https://future.futureverse.org/reference/cancel.md)
  instead. The default for
  [`cancel()`](https://future.futureverse.org/reference/cancel.md) is to
  interrupt as well. One reason for the change is that the word
  “interrupt” conveys the *mechanism*, whereas the “cancel” conveys the
  *intent*, which is the preferred style. Another reason was that
  `interrupt()` masked ditto of the popular **rlang** package, and vice
  versa - the choice
  [`cancel()`](https://future.futureverse.org/reference/cancel.md) has
  fewer name clashes.

## Version 1.40.0

CRAN release: 2025-04-10

This is the first rollout of three major updates, which is now possible
due to a multi-year effort of internal re-designs, work with package
maintainers, release, and repeat. This release comes with a large
redesign of how future backends are implemented internally. One goal is
to lower the threshold for implementing exciting, new features, that has
been on hold for too long. Some of these features are available already
in this release, and more are to come in near-future releases. Another
goal is to make it straightforward to implement a new backend.

This update is fully backward compatible with previous versions.
Developers and end-users can expect business as usual. Like all
releases, this version has been [validated
thoroughly](https://www.futureverse.org/quality.html) via
reverse-dependency checks, **future.tests** checks, and more.

### New Features

- Now [`with()`](https://rdrr.io/r/base/with.html) can be used to
  evaluate R expressions, including futures, using a temporary future
  plan. For example, `with(plan(multisession), { expr })` evaluates
  `{ expr }` using multisession futures, before reverting back to plan
  set previously by the user. To do the same inside a function, set
  `with(plan(multisession), local = TRUE)`, which uses multisession
  futures until the function exits.

- Add `interrupt()`, which interrupts a future, if the parallel backend
  supports it, otherwise it is silently ignored. It can also be used on
  a container (i.e. lists, `listenv`:s and environment) of futures.
  Interrupts are enabled by default for `multicore` and `multisession`
  futures. Interrupts are disabled by default for `cluster` futures,
  because there parallel workers may be running on remote machines where
  the overhead of interrupting such workers might be too large. To
  override the defaults, specify
  [`plan()`](https://future.futureverse.org/reference/plan.md) argument
  `interrupts`,
  e.g. `plan(cluster, workers = hosts, interrupts = TRUE)`.

- Add [`reset()`](https://future.futureverse.org/reference/reset.md),
  which resets a future that has completed, failed, or been interrupted.
  The future is reset back to a lazy, vanilla future that can be
  relaunched.

- [`value()`](https://future.futureverse.org/reference/value.md) on
  containers gained argument `reduce`, which specifies a function for
  reducing the values, e.g. `` value(fs, reduce = `+`) ``. Optional
  attribute `init` controls the initial value. Note that attributes must
  not be set on primitive functions. As a workaround, use
  `reduce = structure("+", init = 42)`.

- [`value()`](https://future.futureverse.org/reference/value.md) on
  containers gained argument `inorder`, which can be used to control
  whether standard output and conditions are relayed in order of `x`, or
  as soon as a future in `x` is resolved. It also controls the order of
  how values are reduced.

- [`value()`](https://future.futureverse.org/reference/value.md) gained
  argument `drop` to turn resolved futures into minimal, invalid
  light-weight futures after their values have been returned. This
  reduces the memory use. This is particularly useful when using
  `reduce` in combination with `inorder = FALSE`. For instance, if you
  have a list of futures `fs`, and you know that you will not need to
  query the futures for their values more than once, then it is memory
  efficient and more performant to use
  `` v <- value(fs, reduce = `+`, inorder = FALSE, drop = TRUE) ``.

- [`value()`](https://future.futureverse.org/reference/value.md) on
  containers cancels non-resolved futures if an error is detected in one
  of the futures.

- Add
  [`minifuture()`](https://future.futureverse.org/reference/future.md),
  which is like
  [`future()`](https://future.futureverse.org/reference/future.md), but
  with different default arguments resulting in less overhead with the
  added burden of having to specify globals and packages, not having
  conditions and standard output relayed, and ignoring random number
  generation.

- Printing [`plan()`](https://future.futureverse.org/reference/plan.md)
  will output details on the future backend, e.g. number of workers,
  number of free workers, backend settings, and summary of resolved and
  non-resolved, active futures.

- Interrupted futures are now handled and produce an informative error.

- Timeout errors triggered by
  [`setTimeLimit()`](https://rdrr.io/r/base/setTimeLimit.html) are now
  relayed.

- Failures to launch a future are now detected, handled, and relayed as
  an error with details on why it failed.

- Failed workers are automatically detected and relaunched, if supported
  by the parallel backend. For instance, if a `cluster` worker is
  interrupted, or crashes for other reasons, it will be relaunched. This
  works for both local and remote workers.

- A future must close any connections or graphical devices it opens, and
  must never close ones that it did not open. Now
  [`value()`](https://future.futureverse.org/reference/value.md)
  produces a warning if such misuse is detected. This may be upgraded to
  an error in future releases. The default behavior can be controlled
  via an R option. Reverse dependency checks spotted one CRAN package,
  out of 426, that left stray connections behind.

- All parallel backends now prevent nested parallelization, unless
  explicitly allowed, e.g. settings recognized by
  [`parallelly::availableCores()`](https://parallelly.futureverse.org/reference/availableCores.html)
  or set by the future
  [`plan()`](https://future.futureverse.org/reference/plan.md).
  Previously, this had to be implemented by each backend, but now it’s
  handled automatically by the future framework.

- Add new FutureBackend API for writing future backends. Please use with
  care, because there will be further updates in the next few release
  cycles.

- The maximum total size of objects sent to and from the worker can now
  be configured per backend,
  e.g. `plan(multisession, maxSizeOfObjects = 10e6)` will produce an
  error if the total size of globals exceeds 10 MB.

- Backends `sequential` and `multicore` no longer have a limit on the
  maximum size of globals, i.e. they now default to
  `maxSizeOfObjects = +Inf`. Backends `cluster` and `multisession` also
  default to `maxSizeOfObjects = +Inf`, unless R option
  `future.globals.maxSize` (sic!) is set.

### Bug Fixes

- Now ‘interrupt’ conditions are captured during the evaluation of the
  future, and result in the evaluation being terminated with a
  `FutureInterruptError`. Not all backends manage to catch interrupts,
  leading to the parallel R workers to terminate, resulting in a regular
  `FutureError`. Previously, interrupts would result in
  non-deterministic behavior and errors depending on the future backend.

- Timeout errors triggered by
  [`setTimeLimit()`](https://rdrr.io/r/base/setTimeLimit.html) were
  likely to render the future and the corresponding worker invalid.

- Identified and fixed one reason for why `cluster` and `multisession`
  futures could result in errors on “Unexpected result (of class ‘NULL’
  != ‘FutureResult’) retrieved for MultisessionFuture future … This
  suggests that the communication with ‘RichSOCKnode’
  [\#1](https://github.com/futureverse/future/issues/1) on host
  ‘localhost’ (R Under development (unstable) (2025-03-23 r88038),
  platform x86_64-pc-linux-gnu) is out of sync.”

- Switching plan while having active futures would likely result in the
  active futures becoming corrupt, resulting in unpredictable errors
  when querying the future by, for instance,
  [`value()`](https://future.futureverse.org/reference/value.md), but
  also
  [`resolved()`](https://future.futureverse.org/reference/resolved.md),
  which should never produce an error. Now such futures become
  predictable, interrupted futures.

### Documentation

- Updated the future topology vignette with information on the
  CPU-overuse protection error that may occur when using a nested future
  plan and how to avoid it.

### Cleanup

- Starting with **future** 1.20.0 (2020-10-30), several low-level
  functions for creating and working PSOCK and MPI clusters were moved
  to the **parallelly** package. For backward-compatibility reasons,
  those functions were kept in **future** as re-exports,
  e.g. [`future::makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  still works, whereas
  [`parallelly::makeClusterPSOCK()`](https://parallelly.futureverse.org/reference/makeClusterPSOCK.html)
  is the preferred use. The long-term goal is to clean out these
  re-exports. Starting with this release, the **future** package no
  longer re-exports `autoStopCluster()`, `makeClusterMPI()`,
  `makeNodePSOCK()`.

## Version 1.34.0

CRAN release: 2024-07-29

### New Features

- Added support for backend maintainers to specify “cleanup” hook
  functions on future strategies, which are called when switching future
  plan. These hook functions are specified via the optional `cleanup`
  attribute, cf. `attr(cluster, "cleanup")`.

### Performance

- Size calculation of globals is now done using the much faster
  [`parallelly::serializedSize()`](https://parallelly.futureverse.org/reference/serializedSize.html).

### Bug Fixes

- [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  for `ClusterFuture`:s would produce
  `Error: 'inherits(future, "Future")' is not TRUE` instead of an
  intended, informative error message that the connection to the
  parallel worker is broken.

## Version 1.33.2

CRAN release: 2024-03-26

### Performance

- Decreased the overhead of launching futures that occurred for future
  strategies that used a complex `workers` argument. For example,
  `plan(cluster, workers = cl)`, where `cl` is a `cluster` object, would
  come with an extra overhead, because the `workers` object was
  unnecessarily transferred to the cluster nodes.

### Miscellaneous

- Now `plan(multisession, workers = I(n))`, and same for `cluster`,
  preserves the “AsIs” class attribute on the `workers` argument so that
  it is propagated to `parallelly::makeClusterWorkers()`.

### Documentation

- Clarify that packages must not change any of the `future.*` options.

## Version 1.33.1

CRAN release: 2023-12-22

### Bug Fixes

- [`getExpression()`](https://future.futureverse.org/reference/getExpression.md)
  on ‘cluster’ future could under some circumstances call
  [`local()`](https://rdrr.io/r/base/eval.html) on the global search
  path rather than [`base::local()`](https://rdrr.io/r/base/eval.html)
  as intended. For example, if a package that exports its own
  [`local()`](https://rdrr.io/r/base/eval.html) function was attached,
  then that would be called instead, often leading to a
  hard-to-troubleshoot error.

## Version 1.33.0

CRAN release: 2023-07-01

### New Features

- When a ‘cluster’ future fails to communicate with the parallel worker,
  it does a post-mortem analysis to figure out why, including inspecting
  whether the worker process is still alive or not. In previous
  versions, this only worked for workers running on the current machine.
  Starting with this version, it also attempts to check this for remote
  versions.

### Bug Fixes

- If a ‘multicore’ future failed, because the parallel process crashed,
  the corresponding parallel-worker slot was never released. Now it is
  removed if it can confirm that the forked worker process is no longer
  alive.

### Deprecated and Defunct

- The ‘multiprocess’ strategy has now been fully removed. Please use
  ‘multisession’ (recommended) or ‘multicore’ instead.

## Version 1.32.0

CRAN release: 2023-03-07

### New Features

- Add prototype of an internal event-logging framework for the purpose
  of profiling futures and their backends.

- Add option `future.globalenv.onMisuse` for optionally asserting that a
  future expression does not result in variables being added to the
  global environment.

- Add option `future.onFutureCondition.keepFuture` for controlling
  whether `FutureCondition` objects should keep a copy of the `Future`
  object or not. The default is to keep a copy, but if the future
  carries large global objects, then the `FutureCondition` will also be
  large, which can result in memory issues and slow downs.

### Miscellaneous

- Fix a **future.tests** check that occurred only on MS Windows.

### Deprecated and Defunct

- The ‘multiprocess’ strategy, which has been deprecated since future
  1.20.0 \[2020-10-30\] is now defunct. Please use ‘multisession’
  (recommended) or ‘multicore’ instead.

- Add optional assertion of the internal Future `state` field.

## Version 1.31.0

CRAN release: 2023-02-01

### Significant Changes

- Remove function `remote()`. Note that `plan(remote, ...)` has been
  deprecated since **future** 1.24.0 \[2022-02-19\] and defunct since
  **future** 1.30.0 (2022-12-15).

### Documentation

- Add example to the ‘Common Issues with Solutions’ vignette on how
  **magrittr** pipes can result in an error when used with the future
  assignment operator and how to fix it.

### Bug Fixes

- Error messages that contain a deparsed version of the future
  expression could become very large in cases where the expression
  comprises expanded, large objects. Now only the first 100 lines of the
  expression are deparsed.

### Deprecated and Defunct

- Deprecated `plan(multiprocess, ...)` now equals `plan(sequential)`,
  while still producing one warning each time a future is created.

- Argument `local` is defunct and has been removed. Previously only
  `local = FALSE` was defunct.

- Remove defunct argument `value` from all
  [`resolve()`](https://future.futureverse.org/reference/resolve.md)
  methods.

- Remove defunct functions `transparent()` and `TransparentFuture()`.

## Version 1.30.0

CRAN release: 2022-12-15

### Bug Fixes

- [`futureOf()`](https://future.futureverse.org/reference/futureOf.md)
  used
  [`listenv::map()`](https://listenv.futureverse.org/reference/mapping.html),
  which is deprecated in **listenv** (\>= 0.9.0) in favor of
  [`listenv::mapping()`](https://listenv.futureverse.org/reference/mapping.html).

- Starting with R (\>= 4.2.0), the internal function `myInternalIP()` no
  longer detected when an attempted system call failed, resulting in an
  obscure error instead of falling back to alternatives. This was
  because errors produced by
  [`system2()`](https://rdrr.io/r/base/system2.html) no longer inherits
  from class `simpleError`.

### Deprecated and Defunct

- Strategy ‘remote’ was deprecated in **future** 1.24.0 and is now
  defunct. Use `plan(cluster, ..., persistent = TRUE)` instead. Note
  that `persistent = TRUE` will eventually also become deprecated and
  defunct, but by then we will have an alternative solution available.

## Version 1.29.0

CRAN release: 2022-11-06

### Documentation

- Add section ‘Making sure to stop parallel workers’ to the ‘Best
  Practices for Package Developers’, which explains why `R CMD check`
  may produce “checking for detritus in the temp directory … NOTE” and
  how to avoid them.

### Bug Fixes

- The evaluation of a *sequential* future would reset any warnings
  collected by R prior to creating the future. This only happened with
  `plan(sequential)` and when `getOption("warn") == 0`. This bug was
  introduced in **future** 1.26.0 \[2022-05-27\].

### Deprecated and Defunct

- Using the deprecated `plan(multiprocess)` will now trigger a
  deprecation warning *each* time a `multiprocess` future is created.
  This means that a lot of warnings could be produced. Note that
  `multiprocess` has been deprecated since **future** 1.20.0
  \[2020-10-30\]. Please use `multisession` (recommended) or `multicore`
  instead.

- Removing
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md),
  which has been defunct since **future** 1.23.0. Use
  [`value()`](https://future.futureverse.org/reference/value.md)
  instead.

## Version 1.28.0

CRAN release: 2022-09-02

### Documentation

- Mention how `source(..., local = TRUE)` is preferred over
  [`source()`](https://rdrr.io/r/base/source.html) when used inside
  futures.

### Bug Fixes

- `do.call(plan, args = list(multisession, workers = 2))` would ignore
  the `workers` argument, and any other arguments.

### Deprecated and Defunct

- Previously deprecated use of `local = FALSE` with futures is now
  defunct.

- The R option to temporarily allow `plan(transparent)` although it was
  declared defunct has now been removed; `plan(transparent)`, together
  with functions `transparent()` and `TransparentFuture()` are now
  formally defunct.

- Using argument `persistent` with multisession futures is now defunct.
  Previously only `persistent = TRUE` was defunct.

### Miscellaneous

- Use CSS style to align image to the right instead of non-HTML5
  attribute `align="right"`.

- Avoid nested `<em>` tags in HTML-generated help pages.

## Version 1.27.0

CRAN release: 2022-07-22

### New Features

- The fallback to sequential processing done by ‘multicore’ and
  ‘multisession’ when `workers = 1` can now be overridden by specifying
  `workers = I(1)`.

### Bug Fixes

- Some warnings and errors showed the wrong call.

- [`print()`](https://rdrr.io/r/base/print.html) for `FutureResult`
  would report captured conditions all with class `list`, instead of
  their condition classes.

## Version 1.26.1

CRAN release: 2022-05-27

### Miscellaneous

- TESTS: `R CMD check --as-cran` on R-devel and MS Windows would trigger
  a NOTE on “Check: for detritus in the temp directory” and “Found the
  following files/directories: ‘Rscript1349cb8aeeba0’ …”. There were two
  package tests that explicitly created PSOCK clusters without stopping
  them. A third test launched multisession future without resolving it,
  which prevented the PSOCK worker to terminate. This was not detected
  in R 4.2.0. It is not a problem on macOS and Linux, because there
  background workers are automatically terminated when the main R
  session terminates.

## Version 1.26.0

### Significant Changes

- R options and environment variables are now reset on the workers after
  future is resolved as they were after any packages required by the
  future have been loaded and attached. Previously, they were reset to
  what they were before these were loaded and attached. In addition,
  only pre-existing R options and environment variables are reset. Any
  new ones added are not removed for now, because we do not know which
  added R options or environment variables might have been added from
  loading a package and that are essential for that package to work.

- If the current working directory was changed while evaluating the
  future expression, the current working directory is now reset when the
  future has been resolved.

### New Features

- [`futureSessionInfo()`](https://future.futureverse.org/reference/futureSessionInfo.md)
  gained argument `anonymize`. If TRUE (default), host and user names
  are anonymized.

- [`futureSessionInfo()`](https://future.futureverse.org/reference/futureSessionInfo.md)
  now also reports on the main R session details.

### Bug Fixes

- The bug fix in **future** 1.22.0 that addressed the issue where object
  `a` in `future(fcn(), globals = list(a = 42, fcn = function() a))`
  would not be found has been redesigned in a more robust way.

- Use of packages such as **data.table** and **ff** in cluster and
  multisession futures broke in **future** 1.25.0. For **data.table**,
  we saw “Error in setalloccol(ans) : verbose must be TRUE or FALSE”.
  For **ff**, we saw “Error in splitted\$path\[nopath\] \<-
  getOption(”fftempdir”) : replacement has length zero”. See
  ‘Significant Changes’ for why and how this was fixed.

- The deprecation warning for using `local = FALSE` was silenced for
  sequential futures since **future** 1.25.0.

- [`futureCall()`](https://future.futureverse.org/reference/future.md)
  ignored arguments `stdout`, `conditions`, `earlySignal`, `label`, and
  `gc`.

### Deprecated and Defunct

- Strategy ‘transparent’ was deprecated in **future** 1.24.0 and is now
  defunct. Use `plan(sequential, split = TRUE)` instead.

- Strategy ‘multiprocess’ was deprecated in **future** 1.20.0, and
  ‘remote’ was deprecated in **future** 1.24.0. Since then, attempts to
  use them in
  [`plan()`](https://future.futureverse.org/reference/plan.md) would
  produce a deprecation warning, which was limited to one per R session.
  Starting with this release, this warning is now produced whenever
  using [`plan()`](https://future.futureverse.org/reference/plan.md)
  with these deprecated future strategies.

## Version 1.25.0

CRAN release: 2022-04-24

### Significant Changes

- R options and environment variables are now reset on the workers after
  future is resolved so that any changes to them by the future
  expression have no effect on following futures.

### New Features

- Now `f <- future(..., stdout = structure(TRUE, drop = TRUE))` will
  cause the captured standard output to be dropped from the future
  object as soon as it has been relayed once, for instance, by
  `value(f)`. Similarly,
  `conditions = structure("conditions", drop = TRUE)` will drop captured
  non-error conditions as soon as they have been relayed. This can help
  decrease the amount of memory used, especially if there are many
  active futures.

- Now [`resolve()`](https://future.futureverse.org/reference/resolve.md)
  respects option `future.wait.interval`. Previously, it was hardcoded
  to poll for results every 0.1 seconds.

### Beta Features

- Now, [`value()`](https://future.futureverse.org/reference/value.md)
  will only attempt to recover UTF-8 symbols in the captured standard
  output if the future was evaluated on an MS Windows that does not
  support capturing of UTF-8 symbols. Support for UTF-8 capturing on
  also MS Windows was added in R 4.2.0, but it typically requires an
  up-to-date MS Windows 10 or MS Windows Server 2022.

### Performance

- The default value for option `future.wait.interval` was decreased from
  0.2 seconds to 0.01 seconds. This controls the polling frequency for
  finding an available worker when all workers are currently busy.
  Starting with this release, this option also controls the polling
  frequency of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md).

### Bug Fixes

- A bug was introduced in **future** 1.24.0 \[2022-02-19\] that caused
  future plan tweaking to break, e.g. `plan(multicore, workers = 2)` and
  `plan(sequential, split = TRUE)` introduced breaking side effects to
  the futures evaluated.

## Version 1.24.0

CRAN release: 2022-02-19

### Significant Changes

- Now `future(..., seed = TRUE)` forwards the RNG state in the calling R
  session. Previously, it would leave it intact.

### New Features

- Now [`plan()`](https://future.futureverse.org/reference/plan.md) and
  [`tweak()`](https://future.futureverse.org/reference/plan.md) preserve
  calls in arguments,
  e.g. `plan(multisession, workers = 2, rscript_startup = quote(options(socketOptions="no-delay")))`,
  and `tweak(..., abc = quote(x == y))`.

### Bug Fixes

- [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  would produce “Error: ‘is.character(name)’ is not TRUE” for
  `plan(multisession, workers = 1)`.

- Internal calls to `FutureRegistry(action = "collect-first")` and
  `FutureRegistry(action = "collect-last")` could signal errors early
  when polling
  [`resolved()`](https://future.futureverse.org/reference/resolved.md).

### Deprecated and Defunct

- Strategy ‘remote’ is deprecated in favor of ‘cluster’. The
  [`plan()`](https://future.futureverse.org/reference/plan.md) function
  will give an informative deprecation warning when ‘remote’ is used.
  For now, this warning is given only once per R session.

- Strategy ‘transparent’ is deprecated in favor of ‘sequential’ with
  argument `split = TRUE` set. The
  [`plan()`](https://future.futureverse.org/reference/plan.md) function
  will give an informative deprecation warning when ‘transparent’ is
  used. For now, this warning is given only once per R session.

## Version 1.23.0

CRAN release: 2021-10-31

### Significant Changes

- [`plan()`](https://future.futureverse.org/reference/plan.md) now
  produces a one-time warning if a ‘transparent’ strategy is set. The
  warning reminds the user that ‘transparent’ should only be used for
  troubleshooting purposes and never be used in production. These days
  `plan(sequential, split = TRUE)` together with
  [`debug()`](https://rdrr.io/r/base/debug.html) is probably a better
  approach for troubleshooting. The long-term plan is to deprecate the
  ‘transparent’ strategy.

- Support for `persistent = TRUE` with multisession futures is defunct.

### Beta Features

- UTF-8 symbols outputted on MS Windows would be relayed as escaped
  symbols, e.g. a UTF-8 check mark symbol (`\u2713`) would be relayed as
  `<U+2713>` (8 characters). The reason for this is a limitation in R
  itself on MS Windows. Now,
  [`value()`](https://future.futureverse.org/reference/value.md)
  attempts to recover such MS Windows output to UTF-8 before relaying
  it. There is an option for disabling this new feature.

### Miscellaneous

- TESTS: Using more robust emulation of crashed forked parallel workers
  after understanding that [`quit()`](https://rdrr.io/r/base/quit.html)
  must not be used in forked R processes.

### Bug Fixes

- Now `future(..., seed)` will set the random seed as late as possible
  just before the future expression is evaluated. Previously it was done
  before package dependencies where attached, which could lead to
  non-reproduce random numbers in case a package dependency would update
  the RNG seed when attached.

### Deprecated and Defunct

- [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md),
  which has been deprecated since **future** 1.20.0, is now defunct. Use
  [`value()`](https://future.futureverse.org/reference/value.md)
  instead.

- Support for `persistent = TRUE` with multisession futures is defunct.
  If still needed, a temporary workaround is to use cluster futures.
  However, it is likely that support for `persistent` will eventually be
  deprecated for all future backends.

- Argument `value` of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md),
  deprecated since **future** 1.15.0, is defunct in favor of argument
  `result`.

## Version 1.22.1

CRAN release: 2021-08-25

### Miscellaneous

- Disable package test that emulates crashing of forked parallel workers
  when using `parallel::makeCluster(..., type = "FORK")`. This test is
  disabled on macOS, where it appears that the main R session becomes
  unstable after the FORK node is terminated.

## Version 1.22.0

### Significant Changes

- A lazy future remains a generic future until it is launched, which
  means it is not assigned a future backend class until launched.

- Argument `seed` for
  [`futureAssign()`](https://future.futureverse.org/reference/futureAssign.md)
  and
  [`futureCall()`](https://future.futureverse.org/reference/future.md)
  now defaults to FALSE just like for
  [`future()`](https://future.futureverse.org/reference/future.md).

- `R_FUTURE_*` environment variables are now only read when the
  **future** package is loaded, where they set the corresponding
  `future.*` option. Previously, some of these environment variables
  were queried by different functions as a fallback to when an option
  was not set. By only parsing them when the package is loaded, it
  decrease the overhead in functions, and it clarifies that options can
  be changed at runtime whereas environment variables should only be set
  at startup.

### Performance

- The overhead of initiating futures has been significantly reduced. For
  example, the roundtrip time for `value(future(NULL))` is about twice
  as fast for ‘sequential’, ‘cluster’, and ‘multisession’ futures. For
  ‘multicore’ futures the roundtrip speedup is about 20%. The speedup
  comes from pre-compiling the R expression that will be used to resolve
  the future expression into R expression templates which then can
  quickly compiled for each future. This speeds up the creation of these
  expression by ~10 times, compared when re-compiling them each time.

- The default timeout for
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  was decreased from 0.20 to 0.01 seconds for cluster/multisession and
  multicore futures, which means they will spend less time waiting for
  results when they are not available.

### New Features

- Analogously to how globals may be scanned for “non-exportable” objects
  when option `future.globals.onReference` is set to `"error"` or
  `"warning"`,
  [`value()`](https://future.futureverse.org/reference/value.md) will
  now check for similar problems in the resolved value object. An
  example of this is `f <- future(xml2::read_xml("<body></body>"))`,
  which will result in an invalid `xml_document` object if run in
  parallel, because such objects cannot be transferred between R
  processes.

- In addition to specifying which condition classes to be captured and
  relayed, it is now possible to also specify condition classes to be
  ignored. For example,
  `conditions = structure("condition", exclude = "message")` captures
  all conditions but message conditions.

- Now cluster futures use `homogeneous = NULL` as the default instead of
  `homogeneous = TRUE`. The new default will result in the
  **parallelly** package trying to infer whether TRUE or FALSE should be
  used based on the `workers` argument.

- Now the post-mortem analysis report of multicore and cluster futures
  in case their results could not be retrieved include information on
  globals and their sizes, and if some of them are non-exportable. A
  similar, detailed report is also produced when a cluster future fails
  to set up and launch itself on a parallel worker.

- if option `future.fork.multithreading.enable` is FALSE,
  **RcppParallel**, in addition to **OpenMP**, is forced to run with a
  single-threaded whenever running in a forked process (=‘multicore’
  futures). This is done by setting environment variable
  `RCPP_PARALLEL_NUM_THREADS` to 1.

- Add
  [`futureSessionInfo()`](https://future.futureverse.org/reference/futureSessionInfo.md)
  to get a quick overview of the future framework, its current setup,
  and to run simple tests on it.

- Now `plan(multicore)` warns immediately if multicore processing, that
  is, forked processing, is not supported, e.g. when running in the
  RStudio Console.

### Bug Fixes

- `plan(multiprocess, workers = n)` did not warn about ‘multiprocess’
  being deprecated when argument `workers` was specified.

- [`getGlobalsAndPackages()`](https://future.futureverse.org/reference/getGlobalsAndPackages.md)
  could throw a false error on “Did you mean to create the future within
  a function? Invalid future expression tries to use global `...`
  variables that do not exist: ” when `...` is solely part of a formula
  or used in some S4 generic functions.

- When enabled, option `future.globals.onReference` could falsely alert
  on ‘Detected a non-exportable reference (externalptr) in one of the
  globals (\<unknown\>) used in the future expression’ in globals,
  e.g. when using **future.apply** or **furrr** map-reduce functions
  when using a ‘multisession’ backend.

- `future(fcn(), globals = list(a = 42, fcn = function() a))` would fail
  with “Error in fcn() : object ‘a’ not found” when using sequential or
  multicore futures. This affected also map-reduce calls such as
  `future.apply::future_lapply(1, function(x) a, future.globals = list(a = 42))`.

- Resolving a ‘sequential’ future without globals would result in
  several internal `...future.*` objects being written to the calling
  environment, which might be the global environment.

- Environment variable `R_FUTURE_PLAN` would propagate down with nested
  futures, forcing itself onto also nested future plans. Now it is unset
  in nested futures, resulting in a sequential future strategy unless
  another was explicitly set by
  [`plan()`](https://future.futureverse.org/reference/plan.md).

- Transparent futures no longer warn about `local = FALSE` being
  deprecated. Although `local = FALSE` is being deprecated, it is still
  used internally by ‘transparent’ futures for a while longer. Please do
  not use ‘transparent’ futures in production code and never in a
  package.

- `remote()` could produce an error on “object ‘homogeneous’ not found”.

- [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  for ‘cluster’ futures assumed that the current plan is set to cluster
  too.

## Version 1.21.0

CRAN release: 2020-12-10

### New Features

- In order to handle them conditionally higher up in the call chain,
  warnings and errors produced from using the random number generator
  (RNG) in a future without declaring the intention to use one are now
  of class `RngFutureWarning` and `RngFutureError`, respectively. Both
  of these classes inherits from `RngFutureCondition`.

- Now run-time errors from resolving a future take precedence over
  `RngFutureError`:s. That is,
  `future({ rnorm(1); log("a") }, seed = FALSE)` will signal an error
  ‘log(“a”)’ instead of an RNG error when option `future.rng.onMisuse`
  is set to `"error"`.

### Beta Features

- Add
  [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  to query how many workers are free to take on futures immediately.
  Until all third-party future backends have implemented this, some
  backends might produce an error saying it is not yet supported.

### Bug Fixes

- `future(..., seed = TRUE)` with ‘sequential’ futures would set the RNG
  kind of the parent process. Now it behaves the same regardless of
  future backend.

- Signaling `immediateCondition`:s with ‘multicore’ could result in
  `Error in save_rds(obj, file) : save_rds() failed to rename temporary save file '/tmp/RtmpxNyIyK/progression21f3f31eadc.rds.tmp' (NA bytes; last modified on NA) to '/tmp/RtmpxNyIyK/progression21f3f31eadc.rds' (NA bytes; last modified on NA)`.
  There was an assertion at the end of the internal
  [`save_rds()`](https://future.futureverse.org/reference/save_rds.md)
  function that incorrectly assumed that the target file should exist.
  However, the file might have already been processed and removed by the
  future in the main R session.

- [`value()`](https://future.futureverse.org/reference/value.md) with
  both a run-time error and an RNG mistake would signal the RNG warning
  instead of the run-time error when the for-internal-use-only argument
  `signal` was set to FALSE.

- Due to a mistake introduced in **future** 1.20.0, the package would
  end up assigning a `.packageVersion` object to the global environment
  when loaded.

## Version 1.20.1

CRAN release: 2020-11-03

### Bug Fixes

- `future::plan("multisession")` would produce ‘Error in if (debug)
  mdebug(“covr::package_coverage() workaround …”) : argument is not
  interpretable as logical’ if and only if the **covr** package was
  loaded.

## Version 1.20.0

### Significant Changes

- Strategy ‘multiprocess’ is deprecated in favor of either
  ‘multisession’ or ‘multicore’, depending on operating system and R
  setup. The
  [`plan()`](https://future.futureverse.org/reference/plan.md) function
  will give an informative deprecation warning when ‘multiprocess’ is
  used. This warning is given only once per R session.

- Launching R or Rscript with command-line option `--parallel=n`, where
  n \> 1, will now use ‘multisession’ as future strategy. Previously, it
  would use ‘multiprocess’, which is now deprecated.

- Support for `local = FALSE` is deprecated. For the time being, it
  remains supported for ‘transparent’ futures and ‘cluster’ futures that
  use `persistent = TRUE`. However, note that `persistent = TRUE` will
  also deprecated at some point in the future. These deprecations are
  required in order to further standardize the Future API across various
  types of parallel backends.

- Now multisession workers inherit the package library path from the
  main R session *when they are created*, that is, when calling
  `plan(multisession)`. To avoid this, use
  `plan(multisession, rscript_libs = NULL)`, which is an argument passed
  down to
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md).
  With this update, ‘sequential’, ‘multisession’, and ‘multicore’
  futures see the exact same library path.

- Several functions for managing **parallel**-style processing have been
  moved to a new **parallelly** package. Specifically, functions
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md),
  [`availableWorkers()`](https://future.futureverse.org/reference/re-exports.md),
  [`supportsMulticore()`](https://future.futureverse.org/reference/re-exports.md),
  `as.cluster()`, `autoStopCluster()`, `makeClusterMPI()`,
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md),
  and `makeNodePSOCK()` have been moved. None of them are specific to
  futures per se and are likely useful elsewhere too. Also, having them
  in a separate, standalone package will speed up the process of
  releasing any updates to these functions. The code base of the
  **future** package shrunk about 10-15% from this migration. For
  backward compatibility, the migrated functions remain in this package
  as re-exports.

### New Features

- Setting up a future strategy with argument `split = TRUE` will cause
  the standard output and non-error conditions to be split (“tee:d”) on
  the worker’s end, while still relaying back to the main R session as
  before. This can be useful when debugging with `browse()` or
  [`debug()`](https://rdrr.io/r/base/debug.html),
  e.g. `plan(sequential, split = TRUE)`. Without it, debug output is not
  displayed.

- Now multicore futures relay `immediateCondition`:s in a near-live
  fashion.

- It is now possible to pass any arguments that
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  accepts in the call to `plan(cluster, ...)` and
  `plan(multisession, ...)`. For instance, to set the working directory
  of the cluster workers to a temporary folder, pass argument
  `rscript_startup = "setwd(tempdir())"`. Another example is
  `rscript_libs = c(libs, "*")` to prepend the library path on the
  worker with the paths in `libs`.

- [`plan()`](https://future.futureverse.org/reference/plan.md) and
  [`tweak()`](https://future.futureverse.org/reference/plan.md) check
  for even more arguments that must not be set by either of them.
  Specifically, attempts to adjust the following arguments of
  [`future()`](https://future.futureverse.org/reference/future.md) will
  result in an error: `conditions`, `envir`, `globals`, `packages`,
  `stdout`, and `substitute` in addition to already validated `lazy` and
  `seed`.

- [`tweak()`](https://future.futureverse.org/reference/plan.md) now
  returns a wrapper function that calls the original future strategy
  function with the modified defaults. Previously, it would make a copy
  of the original function with modified argument defaults. This new
  approach will make it possible to introduce new future arguments that
  can be modified by
  [`tweak()`](https://future.futureverse.org/reference/plan.md) and
  [`plan()`](https://future.futureverse.org/reference/plan.md) without
  having to update every future backend package, e.g. the new
  `split = TRUE` argument.

### Documentation

- Add a ‘Best Practices for Package Developers’ vignette.

- Add a ‘How the Future Framework is Validated’ vignette.

### Miscellaneous

- Harmonizing Future constructor functions to also use
  `substitute = TRUE`.

### Bug Fixes

- Since last version, **future** 1.19.1,
  `future(..., conditions = character(0L))` would no longer avoid
  intercepting conditions as intended; instead, it muffles all
  conditions. From now on, use `conditions = NULL`.

- Relaying of `immediateCondition`:s was not near-live for multisession
  and cluster if the underlying PSOCK cluster used `useXDR=FALSE` for
  communication.

- [`print()`](https://rdrr.io/r/base/print.html) for Future would also
  print any attributes of its environment.

- The error message produced by
  [`nbrOfWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  was incomplete.

- Renamed environment variable `R_FUTURE_MAKENODEPSOCK_tries` used by
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  to `R_FUTURE_MAKENODEPSOCK_TRIES`.

- The Mandelbrot demo would produce random numbers without declaring so.

### Deprecated and Defunct

- Strategy ‘multiprocess’ is deprecated in favor of either
  ‘multisession’ or ‘multicore’, depending on operating system and R
  setup.

- [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  is deprecated. Use
  [`value()`](https://future.futureverse.org/reference/value.md)
  instead.

- All backward compatible code for the legacy, defunct, internal
  `Future` element `value` is now removed. Using or relying on it is an
  error.

## Version 1.19.1

CRAN release: 2020-09-22

### Bug Fixes

- When passing `...` as a globals, rather than via arguments, in
  higher-level map-reduce APIs such as **future.apply** and **furrr**,
  arguments in `...` could produce an error on “unused argument”.

## Version 1.19.0

### Significant Changes

- Futures detect when random number generation (RNG) was used to resolve
  them. If a future uses RNG without parallel RNG was requested, then an
  informative warning is produced. To request parallel RNG, specify
  argument `seed`, e.g. `f <- future(rnorm(3), seed = TRUE)` or
  `y %<-% { rnorm(3) } %seed% TRUE`. Higher-level map-reduce APIs
  provide similarly named “seed” arguments to achieve the same. To,
  escalate these warning to errors, set option `future.rng.onMisuse` to
  `"error"`. To silence them, set it to `"ignore"`.

- Now, all non-captured conditions are muffled, if possible. For
  instance, `future(warning("boom"), conditions = c("message"))` will
  truly muffle the warning regardless of backend used. This was needed
  to fix below bug.

### New Features

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  will now retry to create a cluster node up to `tries` (default: 3)
  times before giving up. If argument `port` species more than one port
  (e.g. `port = "random"`) then it will also attempt find a valid random
  port up to `tries` times before giving up. The pre-validation of the
  random port is only supported in R (\>= 4.0.0) and skipped otherwise.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  skips shell quoting of the elements in `rscript` if it inherits from
  `AsIs`.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md),
  or actually `makeNodePSOCK()`, gained argument `quiet`, which can be
  used to silence output produced by `manual = TRUE`.

- If multithreading is disabled but multicore futures fail to
  acknowledge the setting on the current system, then an informative
  `FutureWarning` is produced by such futures.

- Now
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  better supports Slurm. Specifically, if environment variable
  `SLURM_CPUS_PER_TASK` is not set, which requires that option
  `--slurm-cpus-per-task=n` is specified and `SLURM_JOB_NUM_NODES=1`,
  then it falls back to using `SLURM_CPUS_ON_NODE`, e.g. when using
  `--ntasks=n`.

- Now
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  and
  [`availableWorkers()`](https://future.futureverse.org/reference/re-exports.md)
  support LSF/OpenLava. Specifically, they acknowledge environment
  variable `LSB_DJOB_NUMPROC` and `LSB_HOSTS`, respectively.

### Performance

- Now `plan(multisession)`, `plan(cluster, workers = <number>)`, and
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  which they both use internally, sets up localhost workers twice as
  fast compared to versions since **future** 1.12.0, which brings it
  back to par with a bare-bone
  `parallel::makeCluster(..., setup_strategy = "sequential")` setup. The
  slowdown was introduced in **future** 1.12.0 (2019-03-07) when
  protection against leaving stray R processes behind from failed worker
  startup was implemented. This protection now makes use of memoization
  for speedup.

### Bug Fixes

- Sequential and multicore backends, but not multisession, would produce
  errors on “‘…’ used in an incorrect context” in cases where `...` was
  part of argument `globals` and not the evaluation environment.

- Contrary to other future backends, any conditions produced while
  resolving a sequential future using
  `future(..., conditions = character())` would be signaled, although
  the most reasonable expectation would be that they are silenced. Now,
  all non-captured conditions are muffled, if possible.

- Option `future.rng.onMisuse` was not passed down to nested futures.

- Disabling multithreading in forked processes by setting R option
  `future.fork.multithreading.enable` or environment variable
  `R_FUTURE_FORK_MULTITHREADING_ENABLE` to `FALSE` would cause multicore
  futures to always return value `1L`. This bug was introduced in
  **future** 1.17.0 (2020-04-17).

- [`getGlobalsAndPackages()`](https://future.futureverse.org/reference/getGlobalsAndPackages.md)
  did not always return a `globals` element that was of class
  `FutureGlobals`.

- `getGlobalsAndPackages(..., globals)` would recalculate `total_size`
  even when it was already calculated or known to be zero.

- `getGlobalsAndPackages(Formula::Formula(~ x))` would produce “the
  condition has length \> 1” warnings (which will become errors in
  future R versions).

## Version 1.18.0

CRAN release: 2020-07-09

### Significant Changes

- Support for `persistent = TRUE` with multisession futures is
  deprecated.

### New Features

- [`print()`](https://rdrr.io/r/base/print.html) on `RichSOCKcluster`
  gives information not only on the name of the host but also on the
  version of R and the platform of each node (“worker”), e.g. “Socket
  cluster with 3 nodes where 2 nodes are on host ‘localhost’ (R version
  4.0.0 (2020-04-24), platform x86_64-w64-mingw32), 1 node is on host
  ‘n3’ (R version 3.6.3 (2020-02-29), platform x86_64-pc-linux-gnu)”.

- Error messages from cluster future failures are now more informative
  than “Unexpected result (of class ‘NULL’ != ‘FutureResult’)”. For
  example, if the **future** package is not installed on the worker,
  then the error message clearly says so. Even if there is an unexpected
  result error from a PSOCK cluster future, then the error produced
  gives extra information on the node where it failed, e.g. “Unexpected
  result (of class ‘NULL’ != ‘FutureResult’) retrieved for ClusterFuture
  future (label = ‘’, expression = ‘…’): This suggests that the
  communication with `ClusterFuture` worker (‘RichSOCKnode’
  [\#1](https://github.com/futureverse/future/issues/1) on host ‘n3’ (R
  version 3.6.3 (2020-02-29), platform x86_64-pc-linux-gnu)) is out of
  sync.”

- It is now possible to set environment variables on workers before they
  are launched by
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  by specifying them as `"<name>=<value>"` as part of the `rscript`
  vector argument,
  e.g. `rscript = c("ABC=123", "DEF='hello world'", "Rscript")`. This
  works because elements in `rscript` that match regular expression
  `[[:alpha:]_][[:alnum:]_]*=.*` are no longer shell quoted.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  now returns a cluster that in addition to inheriting from
  `SOCKcluster` it will also inherit from `RichSOCKcluster`.

### Bug Fixes

- Made
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  and `makeNodePSOCK()` agile to the name change from
  `parallel:::.slaveRSOCK()` to `parallel:::.workRSOCK()` in R (\>=
  4.1.0).

- `makeClusterPSOCK(..., rscript)` will not try to locate `rscript[1]`
  if argument `homogeneous` is FALSE (or inferred to be FALSE).

- `makeClusterPSOCK(..., rscript_envs)` would result in a syntax error
  when starting the workers due to non-ASCII quotation marks if option
  `useFancyQuotes` was not set to FALSE.

- `plan(list(...))` would produce ‘Error in UseMethod(“tweak”) : no
  applicable method for ’tweak’ applied to an object of class “list”’ if
  a non-function object named ‘list’ was on the search path.

- `plan(x$abc)` with x \<- list(abc = sequential) would produce ‘Error
  in UseMethod(“tweak”) : no applicable method for ’tweak’ applied to an
  object of class “c(‘FutureStrategyList’, ‘list’)”’.

- TESTS: `R_FUTURE_FORK_ENABLE=false R CMD check ...` would produce
  ‘Error: connections left open: …’ when checking the ‘multiprocess’
  example.

### Deprecated and Defunct

- Support for `persistent = TRUE` with multisession futures is
  deprecated. If still needed, a temporary workaround is to use cluster
  futures. However, it is likely that support for `persistent` will
  eventually be deprecated for all future backends.

- Options `future.globals.method`, `future.globals.onMissing`, and
  `future.globals.resolve` are deprecated and produce warnings if set.
  They may only be used for troubleshooting purposes because they may
  affect how futures are evaluated, which means that reproducibility
  cannot be guaranteed elsewhere.

## Version 1.17.0

CRAN release: 2020-04-18

### Significant Changes

- Renamed
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  to [`value()`](https://future.futureverse.org/reference/value.md) to
  clean up and simplify the API.

### New Features

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  gained argument `rscript_envs` for setting environment variables in
  workers on startup, e.g. `rscript_envs = c(FOO = "3.14", "BAR")`.

- Now the result of a future holds session details in case an error
  occurred while evaluating the future.

### Miscellaneous

- Not all CRAN servers have `_R_CHECK_LIMIT_CORES_` set. To better
  emulate CRAN submission checks, the **future** package will, when
  loaded, set this environment variable to ‘TRUE’ if unset and if
  `R CMD check` is running. Note that
  [`future::availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  respects `_R_CHECK_LIMIT_CORES_` and returns at most `2L` (two cores)
  if detected.

### Bug Fixes

- Any globals named `version` and `has_future` would be overwritten with
  “garbage” values internally.

- Disabling of multi-threading when using ‘multicore’ futures did not
  work on all platforms.

### Deprecated and Defunct

- All
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  S3 methods have been renamed to
  [`value()`](https://future.futureverse.org/reference/value.md) since
  they are closely related to the original purpose
  [`value()`](https://future.futureverse.org/reference/value.md). The
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  methods will continue to work but will soon be formally deprecated and
  later be made defunct and finally be removed. Please replace all
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  with [`value()`](https://future.futureverse.org/reference/value.md)
  calls.

## Version 1.16.0

CRAN release: 2020-01-16

### Significant Changes

- Now `oplan <- plan(new_strategy)` returns the list of all nested
  strategies previously set, instead of just the strategy on top of this
  stack. This makes it easier to temporarily use another plan. For the
  old behavior, use `oplan <- plan(new_strategy)[[1]]`.

### New Features

- Now [`value()`](https://future.futureverse.org/reference/value.md)
  detects if a `future(..., seed = FALSE)` call generated random
  numbers, which then might give unreliable results because non-parallel
  safe, non-statistically sound random number generation (RNG) was used.
  If option `future.rng.onMisuse` is `"warning"`, a warning is produced.
  If `"error"`, an error is produced. If `"ignore"` (default), the
  mistake is silently ignored. Using `seed = NULL` is like
  `seed = FALSE` but without performing the RNG validation.

- For convenience, argument `seed` of
  [`future()`](https://future.futureverse.org/reference/future.md) may
  now also be an ordinary single integer random seed. If so, a
  L’Ecuyer-CMRG RNG seed is created from this seed. If `seed = TRUE`,
  then a L’Ecuyer-CMRG RNG seed based on the current RNG state is used.
  Use `seed = FALSE` when it is known that the future does not use RNG.

- `ClusterFuture`:s now relay `immediateCondition`:s back to the main
  process momentarily after they are signaled and before the future is
  resolved.

### Beta Features

- Add support for automatically disabling multi-threading when using
  ‘multicore’ futures. For now, the default is to allow multi-threaded
  processing but this might change in the future. To disable
  multi-threaded, set option `future.fork.multithreading.enable` or
  environment variable `R_FUTURE_FORK_MULTITHREADING_ENABLE` to `FALSE`.
  This requires that **RhpcBLASctl** package is installed.
  Parallelization via multi-threaded processing (done in native code by
  some packages and external libraries) while at the same time using
  forked (aka “multicore”) parallel processing is unstable in some
  cases. Note that this is not only true when using `plan(multicore)`
  but also when using, for instance,
  [`parallel::mclapply()`](https://rdrr.io/r/parallel/mclapply.html).
  This is in beta so the above names and options might change later.

### Bug Fixes

- Evaluation of futures could fail if the global environment contained
  *functions* with the same names as a small set of base R functions,
  e.g. [`raw()`](https://rdrr.io/r/base/raw.html),
  [`list()`](https://rdrr.io/r/base/list.html), and
  [`options()`](https://rdrr.io/r/base/options.html).

- `future(alist(a =))` would produce “Error in objectSize_list(x, depth
  = depth - 1L) : argument”x_kk” is missing, with no default”

### Deprecated and Defunct

- `Future` and `FutureResult` objects with an internal version 1.7 or
  older have been deprecated since 1.14.0 (July 2019) and are now
  defunct.

- Defunct hidden argument `progress` of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md),
  and hidden arguments/fields `condition` and `calls` of `FutureResult`
  are now gone.

## Version 1.15.1

CRAN release: 2019-11-25

### New Features

- The default range of ports that
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  draws a random port from (when argument `port` is not specified) can
  now be controlled by environment variable `R_FUTURE_RANDOM_PORTS`. The
  default range is still `11000:11999` as with the **parallel** package.

### Bug Fixes

- The change introduced to
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  in **future** 1.15.0 would cause lazy futures to block if all workers
  were occupied.

## Version 1.15.0

CRAN release: 2019-11-08

### Significant Changes

- [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  will now launch lazy futures.

### New Features

- Now the “visibility” of future values is recorded and reflected by
  [`value()`](https://future.futureverse.org/reference/value.md).

- Now option `future.globals.onReference` defaults to environment
  variable `R_FUTURE_GLOBALS_ONREFERENCE`.

### Documentation

- Added ‘Troubleshooting’ section to
  [`?makeClusterPSOCK`](https://future.futureverse.org/reference/re-exports.md)
  with instructions on how to troubleshoot when the setup of local and
  remote clusters fails.

### Bug Fixes

- [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  would resignal `immediateCondition`:s despite those should only be
  signaled at most once per future.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  could produce warnings like “cannot open file
  ‘/tmp/alice/Rtmpi69yYF/future.parent=2622.a3e32bc6af7.pid’: No such
  file”, e.g. when launching R workers running in Docker containers.

- Package would set or update the RNG state of R (`.Random.seed`) when
  loaded, which could affect RNG reproducibility.

- Package could set `.Random.seed` to NULL, instead of removing it,
  which in turn would produce a warning on “‘.Random.seed’ is not an
  integer vector but of type ‘NULL’, so ignored” when the next random
  number is generated.

- Now a future assignment to list environments produces more informative
  error messages if attempting to assign to more than one element.

- `makeClusterMPI()` did not work for MPI clusters with `comm` other
  than `1`.

### Deprecated and Defunct

- Argument `value` of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) is
  deprecated. Use `result` instead.

- Use of internal argument `evaluator` to
  [`future()`](https://future.futureverse.org/reference/future.md) is
  now defunct.

## Version 1.14.0

CRAN release: 2019-07-02

### Significant Changes

- All types of conditions are now captured and relayed. Previously, only
  conditions of class `message` and `warning` were relayed.

- If one of the futures in a collection produces an error, then
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  will signal that error as soon as it is detected. This means that
  while calling
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  guarantees to resolve all futures, it does not guarantee that the
  result from all futures are gathered back to the master R session
  before the error is relayed.

### New Features

- [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  now relays `stdout` and signals as soon as possible as long as the
  standard output and the conditions are relayed in their original
  order.

- If a captured condition can be “muffled”, then it will be muffled.
  This helps to prevent conditions from being handled twice by condition
  handlers when futures are evaluated in the main R session,
  e.g. `plan(sequential)`. Messages and warnings were already muffled in
  the past.

- Forked processing is considered unstable when running R from certain
  environments, such as the RStudio environment. Because of this,
  ‘multicore’ futures have been disabled in those cases since **future**
  1.13.0. This change caught several RStudio users by surprise. Starting
  with **future** 1.14.0, an informative one-time-per-session warning
  will be produced when attempts to use ‘multicore’ are made in
  non-supported environments such as RStudio. This warning will also be
  produced when using ‘multiprocess’, which will fall back to using
  ‘multisession’ futures. The warning can be disabled by setting R
  option `future.supportsMulticore.unstable`, or environment variable
  `FUTURE_SUPPORTSMULTICORE_UNSTABLE` to `"quiet"`.

- Now option `future.startup.script` falls back to environment variable
  `R_FUTURE_STARTUP_SCRIPT`.

- Conditions inheriting `immediateCondition` are signaled as soon as
  possible. Contrary to other types of conditions, these will be
  signaled only once per future, despite being collected.

### Bug Fixes

- Early signaling did not take place for
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  for `ClusterFuture` and `MulticoreFuture`.

- When early signaling was enabled, functions such as
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  and [`resolve()`](https://future.futureverse.org/reference/resolve.md)
  would relay captured conditions multiple times. This would, for
  instance, result in the same messages and warnings being outputted
  more than once. Now it is only
  [`value()`](https://future.futureverse.org/reference/value.md) that
  will resignal conditions.

- The validation of connections failed to detect when the connection had
  been serialized (= a `NIL` external pointer) on some macOS systems.

### Deprecated and Defunct

- Argument `progress` of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) is
  now defunct (was deprecated since **future** 1.12.0). Option
  `future.progress` is ignored. This will make room for other
  progress-update mechanisms that are in the works.

- Usage of internal argument `evaluator` to
  [`future()`](https://future.futureverse.org/reference/future.md) is
  now deprecated.

- Removed defunct argument `output` from
  [`FutureError()`](https://future.futureverse.org/reference/FutureCondition.md).

- `FutureResult` fields/arguments `condition` and `calls` are now
  defunct. Use `conditions` instead.

- `Future` and `FutureResult` objects with an internal version 1.7 or
  older are deprecated and will eventually become defunct. Future
  backends that implement their own `Future` classes should update to
  implement a
  [`result()`](https://future.futureverse.org/reference/result.md)
  method instead of a
  [`value()`](https://future.futureverse.org/reference/value.md) method
  for their `Future` classes. All future backends available on CRAN and
  Bioconductor have already been updated accordingly.

## Version 1.13.0

CRAN release: 2019-05-08

### Significant Changes

- Forked processing is now disabled by default when running R via
  RStudio. When disabled, ‘multicore’ futures fall back to ‘sequential’
  futures. This update follows from an RStudio recommendation against
  using *forked* parallel processing from within RStudio because it is
  likely to break the RStudio R session. See
  [`help("supportsMulticore")`](https://future.futureverse.org/reference/re-exports.md)
  for more details, e.g. how to re-enable process forking. Note that
  parallelization via ‘multisession’ is unaffected and will still work
  as before. Also, when forked processing is disabled, or otherwise not
  supported, using `plan("multiprocess")` will fall back to using
  ‘multisession’ futures.

### New Features

- Forked processing can be disabled by setting R option
  `future.fork.enable` to FALSE (or environment variable
  `R_FUTURE_FORK_ENABLE=false`). When disabled, ‘multicore’ futures fall
  back to a ‘sequential’ futures even if the operating system supports
  process forking. If set of TRUE, ‘multicore’ will not fall back to
  ‘sequential’. If NA, or not set (the default), a set of best-practices
  rules will decide whether forking is enabled or not. See
  [`help("supportsMulticore")`](https://future.futureverse.org/reference/re-exports.md)
  for more details.

- Now
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  also recognizes PBS environment variable `NCPUS`, because the PBSPro
  scheduler does not set `PBS_NUM_PPN`.

- If option `future.availableCores.custom` is set to a function, then
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  will call that function and interpret its value as number of cores.
  Analogously, option `future.availableWorkers.custom` can be used to
  specify a hostnames of a set of workers that
  [`availableWorkers()`](https://future.futureverse.org/reference/re-exports.md)
  sees. These new options provide a mechanism for anyone to customize
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  and
  [`availableWorkers()`](https://future.futureverse.org/reference/re-exports.md)
  in case they do not (yet) recognize, say, environment variables that
  are specific the user’s compute environment or HPC scheduler.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  gained support for argument `rscript_startup` for evaluating one or
  more R expressions in the background R worker prior to the worker
  event loop launching. This provides a more convenient approach than
  having to use, say, `rscript_args = c("-e", sQuote(code))`.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  gained support for argument `rscript_libs` to control the R package
  library search path on the workers. For example, to *prepend* the
  folder `~/R-libs` on the workers, use
  `rscript_libs = c("~/R-libs", "*")`, where `"*"` will be resolved to
  the current [`.libPaths()`](https://rdrr.io/r/base/libPaths.html) on
  the workers.

- Debug messages are now prepended with a timestamp.

### Documentation

- Add vignette on ‘Non-Exportable Objects’ (extracted from another
  vignette).

### Bug Fixes

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  did not shell quote the Rscript executable when running its pre-tests
  checking whether localhost Rscript processes can be killed by their
  PIDs or not.

### Deprecated and Defunct

- Argument `value` of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) has
  been renamed to `result` to better reflect that not only values are
  collected when this argument is used. Argument `value` still works for
  backward compatibility, but will eventually be formally deprecated and
  then defunct.

## Version 1.12.0

CRAN release: 2019-03-08

### New Features

- If
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  fails to create one of many nodes, then it will attempt to stop any
  nodes that were successfully created. This lowers the risk for leaving
  R worker processes behind.

- Future results now hold the timestamps when the evaluation of the
  future started and finished.

### Bug Fixes

- Functions no longer produce “partial match of ‘condition’ to
  ‘conditions’” warnings with `options(warnPartialMatchDollar = TRUE)`.

- When future infix operators (`%conditions%`, `%globals%`, `%label%`,
  `%lazy%`, `%packages%`, `%seed%`, and `%stdout%`) that are intended
  for future assignments were used in the wrong context, they would
  incorrectly be applied to the next future created. Now they’re
  discarded.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  in **future** (\>= 1.11.1) produced warnings when argument `rscript`
  had `length(rscript) > 1`.

- Validation of L’Ecuyer-CMRG RNG seeds failed in recent R devel.

- With `options(OutDec = ",")`, the default value of several arguments
  would resolve to `NA_real_` rather than a numeric value resulting in
  errors such as “is.finite(alpha) is not TRUE”.

### Deprecated and Defunct

- Argument `progress` of
  [`resolve()`](https://future.futureverse.org/reference/resolve.md) is
  now deprecated.

- Argument `output` of
  [`FutureError()`](https://future.futureverse.org/reference/FutureCondition.md)
  is now defunct.

- `FutureError` no longer inherits `simpleError`.

## Version 1.11.1.1

CRAN release: 2019-01-26

### Bug Fixes

- When
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  fails to connect to a worker, it produces an error with detailed
  information on what could have happened. In rare cases, another error
  could be produced when generating the information on what the workers
  PID is.

## Version 1.11.1

### New Features

- The defaults of several arguments of
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  and `makeNodePSOCK()` can now be controlled via environment variables
  in addition to R options that were supported in the past. An advantage
  of using environment variables is that they will be inherited by child
  processes, also nested ones.

- The printing of future plans is now less verbose when the `workers`
  argument is a complex object such as a PSOCK cluster object.
  Previously, the output would include verbose output of attributes,
  etc.

### Software Quality

- TESTS: When the **future** package is loaded, it checks whether
  `R CMD check` is running or not. If it is, then a few future-specific
  environment variables are adjusted such that the tests play nice with
  the testing environment. For instance, it sets the socket connection
  timeout for PSOCK cluster workers to 120 seconds (instead of the
  default 30 days!). This will lower the risk for more and more zombie
  worker processes cluttering up the test machine (e.g. CRAN servers) in
  case a worker process is left behind despite the main R processes is
  terminated. Note that these adjustments are applied automatically to
  the checks of any package that depends on, or imports, the **future**
  package.

### Bug Fixes

- Whenever
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  would fail to connect to a worker, for instance due to a port clash,
  then it would leave the R worker process running - also after the main
  R process terminated. When the worker is running on the same machine,
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  will now attempt to kill such stray R processes. Note that
  [`parallel::makePSOCKcluster()`](https://rdrr.io/r/parallel/makeCluster.html)
  still has this problem.

## Version 1.11.0

CRAN release: 2019-01-21

### Significant Changes

- Message and warning conditions are now captured and relayed by
  default.

### New Features

- The future call stack (“traceback”) is now recorded when the
  evaluation of a future produces an error. Use
  [`backtrace()`](https://future.futureverse.org/reference/backtrace.md)
  on the future to retrieve it.

- Now
  [`futureCall()`](https://future.futureverse.org/reference/future.md)
  defaults to `args = list()` making it easier to call functions that do
  not take arguments, e.g. `futureCall(function() 42)`.

- [`plan()`](https://future.futureverse.org/reference/plan.md) gained
  argument `.skip = FALSE`. When TRUE, setting the same future strategy
  as already set will be skipped, e.g. calling `plan(multisession)`
  consecutively will have the same effect as calling it just once.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  produces more informative error messages whenever the setup of R
  workers fails. Also, its verbose messages are now prefixed with
  `[local output]` to help distinguish the output produced by the
  current R session from that produced by background workers.

- It is now possible to specify what type of SSH clients
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  automatically searches for and in what order,
  e.g. `rshcmd = c("<rstudio-ssh>", "<putty-plink>")`.

- Now
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  preserves the global RNG state (`.Random.seed`) also when it draws a
  random port number.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  gained argument `rshlogfile`.

- Cluster futures provide more informative error messages when the
  communication with the worker node is out of sync.

### Bug Fixes

- Argument `stdout` was forced to TRUE when using single-core multicore
  or single-core multisession futures.

- When evaluated in a local environment,
  `futureCall(..., globals = "a")` would set the value of global `a` to
  NULL, regardless if it exists or not and what its true value is.

- `makeClusterPSOCK(..., rscript = "my_r")` would in some cases fail to
  find the intended `my_r` executable.

- ROBUSTNESS: A cluster future, including a multisession one, could
  retrieve results from the wrong workers if a new set of cluster
  workers had been set up after the future was created/launched but
  before the results were retrieved. This could happen because
  connections in R are indexed solely by integers which are recycled
  when old connections are closed and new ones are created. Now cluster
  futures assert that the connections to the workers are valid, and if
  not, an informative error message is produced.

- Calling
  [`result()`](https://future.futureverse.org/reference/result.md) on a
  non-resolved `UniprocessFuture` would signal evaluation errors.

### Deprecated and Defunct

- Removed defunct `future::future_lapply()`. Please use the one in the
  **future.apply** package instead.

## Version 1.10.0

CRAN release: 2018-10-17

### New Features

- Add support for manually specifying globals in addition to those that
  are automatically identified via argument `globals` or `%globals%`.
  Two examples are
  `globals = structure(TRUE, add = list(a = 42L, b = 3.14))` and
  `globals = structure(TRUE, add = c("a", "b"))`. Analogously, attribute
  `ignore` can be used to exclude automatically identified globals.

- The error reported when failing to retrieve the results of a future
  evaluated on a localhost cluster/multisession worker or a
  forked/multicore worker is now more informative. Specifically, it
  mentions whether the worker process is still alive or not.

- Add `makeClusterMPI(n)` for creating MPI-based clusters of a similar
  kind as `parallel::makeCluster(n, type = "MPI")` but that also
  attempts to workaround issues where
  [`parallel::stopCluster()`](https://rdrr.io/r/parallel/makeCluster.html)
  causes R to stall.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  and `makeClusterMPI()` gained argument `autoStop` for controlling
  whether the cluster should be automatically stopped when garbage
  collected or not.

- BETA: Now
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  for `ClusterFuture` is non-blocking also for clusters of type
  `MPIcluster` as created by `parallel::makeCluster(..., type = "MPI")`.

### Bug Fixes

- On Windows, `plan(multiprocess)` would not initiate the workers.
  Instead workers would be set up only when the first future was
  created.

## Version 1.9.0

CRAN release: 2018-07-23

### Significant Changes

- Standard output is now captured and re-outputted when
  [`value()`](https://future.futureverse.org/reference/value.md) is
  called. This new behavior can be controlled by the argument `stdout`
  to [`future()`](https://future.futureverse.org/reference/future.md) or
  by specifying the `%stdout%` operator if a future assignment is used.

### New Features

- R option `width` is passed down so that standard output is captured
  consistently across workers and consistently with the master process.

- Now more `future.*` options are passed down so that they are also
  acknowledged when using nested futures.

### Documentation

- Add vignette on ‘Outputting Text’.

- CLEANUP: Only the core parts of the API are now listed in the help
  index. This was done to clarify the Future API. Help for non-core
  parts are still via cross references in the indexed API as well via
  [`help()`](https://rdrr.io/r/utils/help.html).

### Bug Fixes

- When using forced, nested ‘multicore’ parallel processing, such as
  `plan(list(tweak(multicore, workers = 2), tweak(multicore, workers = 2)))`,
  then the child process would attempt to resolve futures owned by the
  parent process resulting in an error (on ‘bad error message’).

- When using `plan(multicore)`, if a forked worker would terminate
  unexpectedly, it could corrupt the master R session such that any
  further attempts of using forked workers would fail. A forked worker
  could be terminated this way if the user pressed Ctrl-C (the worker
  receives a `SIGINT` signal).

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  produced a warning when environment variable `R_PARALLEL_PORT` was set
  to `random` (e.g. as on CRAN).

- Printing a
  [`plan()`](https://future.futureverse.org/reference/plan.md) could
  produce an error when the deparsed call used to set up the
  [`plan()`](https://future.futureverse.org/reference/plan.md) was
  longer than 60 characters.

### Deprecated and Defunct

- `future::future_lapply()` is defunct (gives an error if called).
  Please use the one in the **future.apply** package instead.

- Argument `output` of
  [`FutureError()`](https://future.futureverse.org/reference/FutureCondition.md)
  is formally deprecated.

- Removed all `FutureEvaluationCondition` classes and related methods.

## Version 1.8.1

CRAN release: 2018-05-03

### New Features

- [`getGlobalsAndPackages()`](https://future.futureverse.org/reference/getGlobalsAndPackages.md)
  gained argument `maxSize`.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  now produces a more informative warning if environment variable
  `R_PARALLEL_PORT` specifies a non-numeric port.

- Now [`plan()`](https://future.futureverse.org/reference/plan.md) gives
  a more informative error message in case it fails, e.g. when the
  internal future validation fails and why.

- Added `UnexpectedFutureResultError` to be used by backends for
  signaling in a standard way that an unexpected result was retrieved
  from a worker.

### Bug Fixes

- When the communication between an asynchronous future and a background
  R process failed, further querying of the future state/results could
  end up in an infinite waiting loop. Now the failed communication error
  is recorded and re-signaled if any further querying attempts.

- Internal, seldom used `myExternalIP()` failed to recognize IPv4
  answers from some of the lookup servers. This could in turn produce
  another error.

- In R (\>= 3.5.0), multicore futures would produce multiple warnings
  originating from querying whether background processes have completed
  or not. These warnings are now suppressed.

## Version 1.8.0

CRAN release: 2018-04-08

### Significant Changes

- Errors produced when evaluating futures are now (re-)signaled on the
  master R process as-is with the original content and class attributes.

### New Features

- More errors related to orchestration of futures are of class
  `FutureError` to make it easier to distinguish them from future
  evaluation errors.

- Add support for a richer set of results returned by resolved futures.
  Previously only the value of the future expression, which could be a
  captured error to be resignaled, was expected. Now a `FutureResult`
  object may be returned instead. Although not supported in this
  release, this update opens up for reporting on additional information
  from the evaluation of futures, e.g. captured output, timing and
  memory benchmarks, etc. Before that can take place, existing future
  backend packages will have to be updated accordingly.

- [`backtrace()`](https://future.futureverse.org/reference/backtrace.md)
  returns only the last call that produced the error. It is
  unfortunately not possible to capture the call stack that led up to
  the error when evaluating a future expression.

### Bug Fixes

- [`value()`](https://future.futureverse.org/reference/value.md) for
  `MulticoreFuture` would not produce an error when a (forked)
  background R workers would terminate before the future expression is
  resolved. This was a limitation inherited from the **parallel**
  package. Now an informative `FutureError` message is produced.

- [`value()`](https://future.futureverse.org/reference/value.md) for
  `MulticoreFuture` would not signal errors unless they inherited from
  `simpleError` - now it’s enough for them to inherits from `error`.

- [`value()`](https://future.futureverse.org/reference/value.md) for
  `ClusterFuture` no longer produces a `FutureEvaluationError`, but
  `FutureError`, if the connection to the R worker has changed (which
  happens if something as drastic as
  [`closeAllConnections()`](https://rdrr.io/r/base/showConnections.html)
  have been called.)

- `futureCall(..., globals = FALSE)` would produce “Error: second
  argument must be a list”, because the explicit arguments were not
  exported. This could also happen when specifying globals by name or as
  a named list.

- Nested futures were too conservative in requiring global variables to
  exist, even when they were false positives.

### Deprecated and Defunct

- `future::future_lapply()` is formally deprecated. Please use the one
  in the **future.apply** package instead.

- Recently introduced `FutureEvaluationCondition` classes are
  deprecated, because they no longer serve a purpose since future
  evaluation conditions are now signaled as-is.

## Version 1.7.0

CRAN release: 2018-02-11

### Significant Changes

- `future_lapply()` has moved to the **future.apply** package available
  on CRAN.

### New Features

- Argument `workers` of future strategies may now also be a function,
  which is called without argument when the future strategy is set up
  and used as is. For instance,
  `plan(multiprocess, workers = halfCores)` where
  `halfCores <- function() { max(1, round(`availableCores()`/ 2)) }`
  will use half of the number of available cores. This is useful when
  using nested future strategies with remote machines.

- On Windows,
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md),
  and therefore `plan(multisession)` and `plan(multiprocess)`, will use
  the SSH client distributed with RStudio as a fallback if neither `ssh`
  nor `plink` is available on the system `PATH`.

- Now [`plan()`](https://future.futureverse.org/reference/plan.md) makes
  sure that
  [`nbrOfWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  will work for the new strategy. This will help catch mistakes such as
  `plan(cluster, workers = cl)` where `cl` is a basic R list rather than
  a `cluster` list early on.

- Added `%packages%` to explicitly control packages to be attached when
  a future is resolved, e.g. `y %<-% { YT[2] } %packages% "data.table"`.
  Note, this is only needed in cases where the automatic identification
  of global and package dependencies is not sufficient.

- Added condition classes `FutureCondition`, `FutureMessage`,
  `FutureWarning`, and `FutureError` representing conditions that occur
  while a future is setup, launched, queried, or retrieved. They do
  *not* represent conditions that occur while evaluating the future
  expression. For those conditions, new classes
  `FutureEvaluationCondition`, `FutureEvaluationMessage`,
  `FutureEvaluationWarning`, and `FutureEvaluationError` exists.

### Documentation

- Vignette ‘Common Issues with Solutions’ now documents the case where
  the future framework fails to identify a variable as being global
  because it is only so conditionally,
  e.g. `if (runif(1) < 1/2) x <- 0; y <- 2 * x`.

### Beta Features

- Added mechanism for detecting globals that *may* not be exportable to
  an external R process (a “worker”). Typically, globals that carry
  connections and external pointers (`externalptr`) can not be exported,
  but there are exceptions. By setting options
  `future.globals.onReference` to `"warning"`, a warning is produced
  informing the user about potential problems. If `"error"`, an error is
  produced. Because there might be false positive, the default is
  `"ignore"`, which will cause above scans to be skipped. If there are
  non-exportable globals and these tests are skipped, a run-time error
  may be produced only when the future expression is evaluated.

### Bug Fixes

- The total size of global variables was overestimated, and dramatically
  so if defined in the global environment and there were large objects
  there too. This would sometimes result in a false error saying that
  the total size is larger than the allowed limit.

- An assignment such as `x <- x + 1` where the left-hand side (LHS) `x`
  is a global failed to identify `x` as a global because the right-hand
  side (RHS) `x` would override it as a local variable. Updates to the
  **globals** package fixed this problem.

- `makeClusterPSOCK(..., renice = 19)` would launch each PSOCK worker
  via `nice +19` resulting in the error “nice: ‘+19’: No such file or
  directory”. This bug was inherited from
  [`parallel::makePSOCKcluster()`](https://rdrr.io/r/parallel/makeCluster.html).
  Now using `nice --adjustment=19` instead.

- Protection against passing future objects to other futures did not
  work for future strategy ‘multicore’.

### Deprecated and Defunct

- `future_lapply()` has moved to the new **future.apply** package
  available on CRAN. The `future::future_lapply()` function will soon be
  deprecated, then defunct, and eventually be removed from the
  **future** package. Please update your code to make use of
  [`future.apply::future_lapply()`](https://future.apply.futureverse.org/reference/future_lapply.html)
  instead.

- Dropped defunct ‘eager’ and ‘lazy’ futures; use ‘sequential’ instead.

- Dropped defunct arguments `cluster` and `maxCores`; use `workers`
  instead.

- In previous version of the **future** package the `FutureError` class
  was used to represent both orchestration errors (now `FutureError`)
  and evaluation errors (now `FutureEvaluationError`). Any usage of
  class `FutureError` for the latter type of errors is deprecated and
  should be updated to `FutureEvaluationError`.

## Version 1.6.2

CRAN release: 2017-10-16

### New Features

- Now [`plan()`](https://future.futureverse.org/reference/plan.md)
  accepts also strings such as `"future::cluster"`.

- Now `backtrace(x[[ER]])` works also for non-environment `x`:s,
  e.g. lists.

### Bug Fixes

- When measuring the size of globals by scanning their content, for
  certain types of classes the inferred lengths of these objects were
  incorrect causing internal subset out-of-range issues.

- [`print()`](https://rdrr.io/r/base/print.html) for `Future` would
  output one global per line instead of concatenating the information
  with commas.

## Version 1.6.1

CRAN release: 2017-09-09

### New Features

- Now exporting
  [`getGlobalsAndPackages()`](https://future.futureverse.org/reference/getGlobalsAndPackages.md).

### Bug Fixes

- `future_lapply()` would give “Error in objectSize.env(x, depth =
  depth - 1L): object ‘nnn’ not found” when for instance ‘nnn’ is part
  of an unresolved expression that is an argument value.

### Software Quality

- FIX: Some of the package assertion tests made too precise assumptions
  about the object sizes, which fails with the introduction of ALTREP in
  R-devel which causes the R’s SEXP header size to change.

## Version 1.6.0

CRAN release: 2017-08-13

### New Features

- Now [`tweak()`](https://future.futureverse.org/reference/plan.md), and
  hence [`plan()`](https://future.futureverse.org/reference/plan.md),
  generates a more informative error message if a non-future function is
  specified by mistake, e.g. calling `plan(cluster)` with the
  **survival** package attached after **future** is equivalent to
  calling `plan(survival::cluster)` when `plan(future::cluster)` was
  intended.

### Bug Fixes

- [`nbrOfWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  gave an error with `plan(remote)`. Fixed by making the ‘remote’ future
  inherit `cluster` (as it should).

### Software Quality

- TESTS: No longer testing forced termination of forked cluster workers
  when running on Solaris. The termination was done by launching a
  future that called [`quit()`](https://rdrr.io/r/base/quit.html), but
  that appeared to have corrupted the main R session when running on
  Solaris.

### Deprecated and Defunct

- Formally defunct ‘eager’ and ‘lazy’ futures; use ‘sequential’ instead.

- Dropped previously defunct `%<=%` and `%=>%` operators.

## Version 1.5.0

CRAN release: 2017-05-26

### Significant Changes

- Multicore and multisession futures no longer reserve one core for the
  main R process, which was done to lower the risk for producing a
  higher CPU load than the number of cores available for the R session.

### New Features

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  now defaults to use the Windows PuTTY software’s SSH client
  `plink -ssh`, if `ssh` is not found.

- Argument `homogeneous` of `makeNodePSOCK()`, a helper function of
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md),
  will default to FALSE also if the hostname is a fully qualified domain
  name (FQDN), that is, it “contains periods”. For instance,
  `c('node1', 'node2.server.org')` will use `homogeneous = TRUE` for the
  first worker and `homogeneous = FALSE` for the second.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  now asserts that each cluster node is functioning by retrieving and
  recording the node’s session information including the process ID of
  the corresponding R process.

- Nested futures sets option `mc.cores` to prevent spawning of recursive
  parallel processes by mistake. Because ‘mc.cores’ controls
  *additional* processes, it was previously set to zero. However, since
  some functions such as `mclapply()` do not support that, it is now set
  to one instead.

### Documentation

- Help on
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  gained more detailed descriptions on arguments and what their defaults
  are.

### Deprecated and Defunct

- Formally deprecated eager futures; use sequential instead.

### Bug Fixes

- `future_lapply()` with multicore / multisession futures, would use a
  suboptimal workload balancing where it split up the data in one chunk
  too many. This is no longer a problem because of how argument
  `workers` is now defined for those type of futures (see note on top).

- `future_lapply()`, as well as lazy multicore and lazy sequential
  futures, did not respect option `future.globals.resolve`, but was
  hardcoded to always resolve globals (`future.globals.resolve = TRUE`).

- When globals larger than the allowed size (option
  `future.globals.maxSize`) are detected an informative error message is
  generated. Previous version introduced a bug causing the error to
  produce another error.

- Lazy sequential futures would produce an error when resolved if
  required packages had been detached.

- [`print()`](https://rdrr.io/r/base/print.html) would not display
  globals gathered for lazy sequential futures.

### Software Quality

- Added package tests for globals part of formulas part of other
  globals, e.g. `purrr::map(x, ~ rnorm(.))`, which requires **globals**
  (\>= 0.10.0).

- Now package tests with
  [`parallel::makeCluster()`](https://rdrr.io/r/parallel/makeCluster.html)
  not only test for `type = "PSOCK"` clusters but also `"FORK"` (when
  supported).

- TESTS: Cleaned up test scripts such that the overall processing time
  for the tests was roughly halved, while preserving the same test
  coverage.

## Version 1.4.0

CRAN release: 2017-03-13

### Significant Changes

- The default for `future_lapply()` is now to *not* generate RNG seeds
  (`future.seed = FALSE`). If proper random number generation is needed,
  use `future.seed = TRUE`. For more details, see help page.

### New Features

- [`future()`](https://future.futureverse.org/reference/future.md) and
  `future_lapply()` gained argument `packages` for explicitly specifying
  packages to be attached when the futures are evaluated. Note that the
  default throughout the **future** package is that all globals and all
  required packages are automatically identified and gathered, so in
  most cases those do not have to be specified manually.

- The default values for arguments `connectTimeout` and `timeout` of
  `makeNodePSOCK()` can now be controlled via global options.

### Random Number Generation

- Now `future_lapply()` guarantees that the RNG state of the calling R
  process after returning is updated compared to what it was before and
  in the exact same way regardless of `future.seed` (except FALSE),
  `future.scheduling` and future strategy used. This is done in order to
  guarantee that an R script calling `future_lapply()` multiple times
  should be numerically reproducible given the same initial seed.

- It is now possible to specify a pre-generated sequence of
  `.Random.seed` seeds to be used for each `FUN(x[[i]], ...)` call in
  `future_lapply(x, FUN, ...)`.

### Performance

- `future_lapply()` scans global variables for non-resolved futures (to
  resolve them) and calculate their total size once. Previously, each
  chunk (a future) would redo this.

### Bug Fixes

- Now `future_lapply(X, FUN, ...)` identifies global objects among `X`,
  `FUN` and `...` recursively until no new globals are found.
  Previously, only the first level of globals were scanned. This is
  mostly thanks to a bug fix in **globals** 0.9.0.

- A future that used a global object `x` of a class that overrides
  [`length()`](https://rdrr.io/r/base/length.html) would produce an
  error if `length(x)` reports more elements than what can be subsetted.

- [`nbrOfWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  gave an error with `plan(cluster, workers = cl)` where `cl` is a
  `cluster` object created by
  [`parallel::makeCluster()`](https://rdrr.io/r/parallel/makeCluster.html),
  etc. This prevented for instance `future_lapply()` to work with such
  setups.

- `plan(cluster, workers = cl)` where
  `cl <- makeCluster(..., type = MPI")` would give an instant error due
  to an invalid internal assertion.

### Deprecated and Defunct

- Previously deprecated arguments `maxCores` and `cluster` are now
  defunct.

- Previously deprecated assignment operators `%<=%` and `%=>%` are now
  defunct.

- `availableCores(method = "mc.cores")` is now defunct in favor of
  `"mc.cores+1"`.

## Version 1.3.0

CRAN release: 2017-02-19

### Significant Changes

- Where applicable, workers are now initiated when calling
  [`plan()`](https://future.futureverse.org/reference/plan.md),
  e.g. `plan(cluster)` will set up workers on all cluster nodes.
  Previously, this only happened when the first future was created.

### New Features

- Renamed ‘eager’ futures to ‘sequential’, e.g. `plan(sequential)`. The
  ‘eager’ futures will be deprecated in an upcoming release.

- Added support for controlling whether a future is resolved eagerly or
  lazily when creating the future, e.g. `future(..., lazy = TRUE)`,
  `futureAssign(..., lazy = TRUE)`, and `x %<-% { ... } %lazy% TRUE`.

- [`future()`](https://future.futureverse.org/reference/future.md),
  [`futureAssign()`](https://future.futureverse.org/reference/futureAssign.md)
  and
  [`futureCall()`](https://future.futureverse.org/reference/future.md)
  gained argument `seed`, which specifies a L’Ecuyer-CMRG random seed to
  be used by the future. The seed for future assignment can be specified
  via `%seed%`.

- [`futureAssign()`](https://future.futureverse.org/reference/futureAssign.md)
  now passes all additional arguments to
  [`future()`](https://future.futureverse.org/reference/future.md).

- Added `future_lapply()` which supports load balancing (“chunking”) and
  perfect reproducibility (regardless of type of load balancing and how
  futures are resolved) via initial random seed.

- Added
  [`availableWorkers()`](https://future.futureverse.org/reference/re-exports.md).
  By default it returns localhost workers according to
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md).
  In addition, it detects common HPC allocations given in environment
  variables set by the HPC scheduler.

- The default for `plan(cluster)` is now `workers = availableWorkers()`.

- Now [`plan()`](https://future.futureverse.org/reference/plan.md) stops
  any clusters that were implicitly created. For instance, a
  multisession cluster created by `plan(multisession)` will be stopped
  when `plan(eager)` is called.

- [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md)
  treats workers that refer to a local machine by its local or canonical
  hostname as “localhost”. This avoids having to launch such workers
  over SSH, which may not be supported on all systems / compute cluster.

- Option `future.debug = TRUE` also reports on total size of globals
  identified and for cluster futures also the size of the individual
  global variables exported.

- Option `future.wait.timeout` (replaces `future.wait.times`) specifies
  the maximum waiting time for a free workers (e.g. a core or a compute
  node) before generating a timeout error.

- Option `future.availableCores.fallback`, which defaults to environment
  variable `R_FUTURE_AVAILABLECORES_FALLBACK` can now be used to specify
  the default number of cores / workers returned by
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  and
  [`availableWorkers()`](https://future.futureverse.org/reference/re-exports.md)
  when no other settings are available. For instance, if
  `R_FUTURE_AVAILABLECORES_FALLBACK=1` is set system wide in an HPC
  environment, then all R processes that uses
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  to detect how many cores can be used will run as single-core
  processes. Without this fallback setting, and without other
  core-specifying settings, the default will be to use all cores on the
  machine, which does not play well on multi-user systems.

### Globals

- Globals part of locally defined functions are now also identified
  thanks to **globals** (\>= 0.8.0) updates.

### Deprecated and Defunct

- Lazy futures and `plan(lazy)` are now deprecated. Instead, use
  `plan(eager)` and then `f <- future(..., lazy = TRUE)` or
  `x %<-% { ... } %lazy% TRUE`. The reason behind this is that in some
  cases code that uses futures only works under eager evaluation
  (`lazy = FALSE`; the default), or vice verse. By removing the “lazy”
  future strategy, the user can no longer override the
  `lazy = TRUE / FALSE` that the developer is using.

### Bug Fixes

- Creation of cluster futures (including multisession ones) would time
  out already after 40 seconds if all workers were busy. New default
  timeout is 30 days (option `future.wait.timeout`).

- [`nbrOfWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md)
  gave an error for `plan(cluster, workers)` where `workers` was a
  character vector or a `cluster` object of the **parallel** package.
  Because of this, `future_lapply()` gave an error with such setups.

- `availableCores(methods = "_R_CHECK_LIMIT_CORES_")` would give an
  error if not running `R CMD check`.

## Version 1.2.0

CRAN release: 2016-11-12

### New Features

- Added
  [`makeClusterPSOCK()`](https://future.futureverse.org/reference/re-exports.md) -
  a version of
  [`parallel::makePSOCKcluster()`](https://rdrr.io/r/parallel/makeCluster.html)
  that allows for more flexible control of how PSOCK cluster workers are
  set up and how they are launched and communicated with if running on
  external machines.

- Added generic `as.cluster()` for coercing objects to cluster objects
  to be used as in `plan(cluster, workers = as.cluster(x))`. Also added
  a [`c()`](https://rdrr.io/r/base/c.html) implementation for cluster
  objects such that multiple cluster objects can be combined into a
  single one.

- Added
  [`sessionDetails()`](https://future.futureverse.org/reference/sessionDetails.md)
  for gathering details of the current R session.

- [`plan()`](https://future.futureverse.org/reference/plan.md) and
  `plan("list")` now prints more user-friendly output.

- On Unix, internal `myInternalIP()` tries more alternatives for finding
  the local IP number.

### Deprecated and Defunct

- `%<=%` is deprecated. Use `%<-%` instead. Same for `%=>%`.

### Bug Fixes

- [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  for lists and list environments of futures where one or more of the
  futures resolved to NULL would give an error.

- [`value()`](https://future.futureverse.org/reference/value.md) for
  `ClusterFuture` would give cryptic error message “Error in stop(ex) :
  bad error message” if the cluster worker had crashed / terminated. Now
  it will instead give an error message like “Failed to retrieve the
  value of `ClusterFuture` from cluster node
  [\#1](https://github.com/futureverse/future/issues/1) on ‘localhost’.
  The reason reported was”error reading from connection”.

- Argument `user` to `remote()` was ignored (since 1.1.0).

## Version 1.1.1

CRAN release: 2016-10-11

### Bug Fixes

- For the special case where ‘remote’ futures use
  `workers = "localhost"` they (again) use the exact same R executable
  as the main / calling R session (in all other cases it uses whatever
  `Rscript` is found in the `PATH`). This was already indeed implemented
  in 1.0.1, but with the added support for reverse SSH tunnels in 1.1.0
  this default behavior was lost.

## Version 1.1.0

CRAN release: 2016-10-10

### New Features

- REMOTE CLUSTERS: It is now very simple to use
  [`cluster()`](https://future.futureverse.org/reference/cluster.md) and
  `remote()` to connect to remote clusters / machines. As long as you
  can connect via SSH to those machines, it works also with these
  future. The new code completely avoids incoming firewall and incoming
  port forwarding issues previously needed. This is done by using
  reverse SSH tunneling. There is also no need to worry about internal
  or external IP numbers.

- Added optional argument `label` to all futures,
  e.g. `f <- future(42, label = "answer")` and
  `v %<-% { 42 } %label% "answer"`.

- Added argument `user` to
  [`cluster()`](https://future.futureverse.org/reference/cluster.md) and
  `remote()`.

- Now all `Future` classes supports
  [`run()`](https://future.futureverse.org/reference/run.md) for
  launching the future and
  [`value()`](https://future.futureverse.org/reference/value.md) calls
  [`run()`](https://future.futureverse.org/reference/run.md) if the
  future has not been launched.

- MEMORY: Now `plan(cluster, gc = TRUE)` causes the background R session
  to be garbage collected immediately after the value is collected.
  Since multisession and remote futures are special cases of cluster
  futures, the same is true for these as well.

- ROBUSTNESS: Now the default future strategy is explicitly set when no
  strategies are set, e.g. when used nested futures. Previously, only
  mc.cores was set so that only a single core was used, but now also
  `plan("default")` set.

- WORKAROUND:
  [`resolved()`](https://future.futureverse.org/reference/resolved.md)
  on cluster futures would block on Linux until future was resolved.
  This is due to a bug in R. The workaround is to use round the timeout
  (in seconds) to an integer, which seems to always work / be respected.

### Globals

- Global variables part of subassignments in future expressions are
  recognized and exported (iff found), e.g. `x$a <- value`,
  `x[["a"]] <- value`, and `x[1,2,3] <- value`.

- Global variables part of formulae in future expressions are recognized
  and exported (iff found), e.g. `y ~ x | z`.

- As an alternative to the default automatic identification of globals,
  it is now also possible to explicitly specify them either by their
  names (as a character vector) or by their names and values (as a named
  list), e.g. `f <- future({ 2*a }, globals = c("a"))` or
  `f <- future({ 2*a }, globals = list(a = 42))`. For future assignments
  one can use the `%globals%` operator,
  e.g. `y %<-% { 2*a } %globals% c("a")`.

### Documentation

- Added vignette on command-line options and other methods for
  controlling the default type of futures to use.

## Version 1.0.1

CRAN release: 2016-07-04

### New Features

- ROBUSTNESS: For the special case where ‘remote’ futures use
  `workers = "localhost"` they now use the exact same R executable as
  the main / calling R session (in all other cases it uses whatever
  `Rscript` is found in the `PATH`).

- `FutureError` now extends `simpleError` and no longer the error class
  of captured errors.

### Documentation

- Adding section to vignette on globals in formulas describing how they
  are currently not automatically detected and how to explicitly export
  them.

### Bug Fixes

- Since **future** 0.13.0, a global `pkg` would be overwritten by the
  name of the last package attached in future.

- Futures that generated
  [`R.oo::Exception`](https://henrikbengtsson.github.io/R.oo/reference/Exception.html)
  errors, they triggered another internal error.

## Version 1.0.0

CRAN release: 2016-06-24

### New Features

- Add support for `remote(..., myip = "<external>")`, which now queries
  a set of external lookup services in case one of them fails.

- Add
  [`mandelbrot()`](https://future.futureverse.org/reference/mandelbrot.md)
  function used in demo to the API for convenience.

- ROBUSTNESS: If `.future.R` script, which is sourced when the
  **future** package is attached, gives an error, then the error is
  ignored with a warning.

- TROUBLESHOOTING: If the future requires attachment of packages, then
  each namespace is loaded separately and before attaching the package.
  This is done in order to see the actual error message in case there is
  a problem while loading the namespace. With
  [`require()`](https://rdrr.io/r/base/library.html)/[`library()`](https://rdrr.io/r/base/library.html)
  this error message is otherwise suppressed and replaced with a generic
  one.

### Globals

- Falsely identified global variables no longer generate an error when
  the future is created. Instead, we leave it to R and the evaluation of
  the individual futures to throw an error if the a global variable is
  truly missing. This was done in order to automatically handle future
  expressions that use non-standard evaluation (NSE),
  e.g. `subset(df, x < 3)` where `x` is falsely identified as a global
  variable.

- Dropped support for system environment variable
  `R_FUTURE_GLOBALS_MAXSIZE`.

### Documentation

- DEMO: Now the Mandelbrot demo tiles a single Mandelbrot region with
  one future per tile. This better illustrates parallelism.

- Documented R options used by the **future** package.

### Bug Fixes

- Custom futures based on a constructor function that is defined outside
  a package gave an error.

- `plan("default")` assumed that the `future.plan` option was a string;
  gave an error if it was a function.

- Various future options were not passed on to futures.

- A startup `.future.R` script is no longer sourced if the **future**
  package is attached by a future expression.

## Version 0.15.0

CRAN release: 2016-06-14

### New Features

- Added remote futures, which are cluster futures with convenient
  default arguments for simple remote access to R, e.g.
  `plan(remote, workers = "login.my-server.org")`.

- Now `.future.R` (if found in the current directory or otherwise in the
  user’s home directory) is sourced when the **future** package is
  attach (but not loaded). This helps separating scripts from
  configuration of futures.

- Added support for
  `plan(cluster, workers = c("n1", "n2", "n2", "n4"))`, where `workers`
  (also for `ClusterFuture()`) is a set of host names passed to
  `parallel::makeCluster(workers)`. It can also be the number of
  localhost workers.

- Added command line option `--parallel=<p>`, which is long for
  `-p <p>`.

- Now command line option `-p <p>` also set the default future strategy
  to multiprocessing (if p \>= 2 and eager otherwise), unless another
  strategy is already specified via option `future.plan` or system
  environment variable `R_FUTURE_PLAN`.

- Now
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  also acknowledges environment variable `NSLOTS` set by Sun/Oracle Grid
  Engine (SGE).

- MEMORY: Added argument `gc = FALSE` to all futures. When TRUE, the
  garbage collector will run at the very end in the process that
  evaluated the future (just before returning the value). This may help
  lowering the overall memory footprint when running multiple parallel R
  processes. The user can enable this by specifying
  `plan(multiprocess, gc = TRUE)`. The developer can control this using
  `future(expr, gc = TRUE)` or
  `v %<-% { expr } %tweak% list(gc = TRUE)`.

### Performance

- Significantly decreased the overhead of creating a future,
  particularly multicore futures.

### Bug Fixes

- Future would give an error with `plan(list("eager"))`, whereas it did
  work with `plan("eager")` and `plan(list(eager))`.

## Version 0.14.0

CRAN release: 2016-05-17

### New Features

- Added
  [`nbrOfWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.md).

- Added informative [`print()`](https://rdrr.io/r/base/print.html)
  method for the `Future` class.

- [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  passes arguments `...` to
  [`value()`](https://future.futureverse.org/reference/value.md) of each
  future.

- Added `FutureError` class.

### Deprecated and Defunct

- Renamed arguments `maxCores` and `cluster` to `workers`. If using the
  old argument names a deprecation warning will be generated, but it
  will still work until made defunct in a future release.

### Bug Fixes

- [`resolve()`](https://future.futureverse.org/reference/resolve.md) for
  lists and environments did not work properly when the set of futures
  was not resolved in order, which could happen with asynchronous
  futures.

## Version 0.13.0

CRAN release: 2016-04-14

### New Features

- Add support to
  [`plan()`](https://future.futureverse.org/reference/plan.md) for
  specifying different future strategies for the different levels of
  nested futures.

- Add
  [`backtrace()`](https://future.futureverse.org/reference/backtrace.md)
  for listing the trace the expressions evaluated (the calls made)
  before a condition was caught.

- Add transparent futures, which are eager futures with early signaling
  of conditioned enabled and whose expression is evaluated in the
  calling environment. This makes the evaluation of such futures as
  similar as possible to how R evaluates expressions, which in turn
  simplifies troubleshooting errors, etc.

- Add support for early signaling of conditions. The default is (as
  before) to signal conditions when the value is queried. In addition,
  they may be signaled as soon as possible, e.g. when checking whether a
  future is resolved or not.

- Signaling of conditions when calling
  [`value()`](https://future.futureverse.org/reference/value.md) is now
  controlled by argument `signal` (previously `onError`).

- Now `UniprocessFuture`:s captures the call stack for errors occurring
  while resolving futures.

- `ClusterFuture()` gained argument `persistent = FALSE`. With
  `persistent = TRUE`, any objects in the cluster R session that was
  created during the evaluation of a previous future is available for
  succeeding futures that are evaluated in the same session. Moreover,
  globals are still identified and exported but “missing” globals will
  not give an error - instead it is assumed such globals are available
  in the environment where the future is evaluated.

- OVERHEAD: Utility functions exported by `ClusterFuture` are now much
  smaller; previously they would export all of the package environment.

### Bug Fixes

- `f <- multicore(NA, maxCores = 2)` would end up in an endless waiting
  loop for a free core if
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  returned one.

- `ClusterFuture()` would ignore `local = TRUE`.

## Version 0.12.0

CRAN release: 2016-02-24

### New Features

- Added multiprocess futures, which are multicore futures if supported,
  otherwise multisession futures. This makes it possible to use
  `plan(multiprocess)` everywhere regardless of operating system.

- Future strategy functions gained class attributes such that it is
  possible to test what type of future is currently used, e.g.
  `inherits(plan(), "multicore")`.

- ROBUSTNESS: It is only the R process that created a future that can
  resolve it. If a non-resolved future is queried by another R process,
  then an informative error is generated explaining that this is not
  possible.

- ROBUSTNESS: Now
  [`value()`](https://future.futureverse.org/reference/value.md) for
  multicore futures detects if the underlying forked R process was
  terminated before completing and if so generates an informative error
  message.

### Performance

- Adjusted the parameters for the schema used to wait for next available
  cluster node such that nodes are polled more frequently.

### Globals

- [`resolve()`](https://future.futureverse.org/reference/resolve.md)
  gained argument `recursive`.

- Added option `future.globals.resolve` for controlling whether global
  variables should be resolved for futures or not. If TRUE, then globals
  are searched recursively for any futures and if found such “global”
  futures are resolved. If FALSE, global futures are not located, but if
  they are later trying to be resolved by the parent future, then an
  informative error message is generated clarifying that only the R
  process that created the future can resolve it. The default is
  currently FALSE.

### Bug Fixes

- FIX: Exports of objects available in packages already attached by the
  future were still exported.

- FIX: Now
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  returns `3L` (=`2L+1L`) instead of `2L` if `_R_CHECK_LIMIT_CORES_` is
  set.

## Version 0.11.0

CRAN release: 2016-01-20

### New Features

- Add multisession futures, which analogously to multicore ones, use
  multiple cores on the local machine with the difference that they are
  evaluated in separate R session running in the background rather than
  separate forked R processes. A multisession future is a special type
  of cluster futures that do not require explicit setup of cluster
  nodes.

- Add support for cluster futures, which can make use of a cluster of
  nodes created by
  [`parallel::makeCluster()`](https://rdrr.io/r/parallel/makeCluster.html).

- Add
  [`futureCall()`](https://future.futureverse.org/reference/future.md),
  which is for futures what
  [`do.call()`](https://rdrr.io/r/base/do.call.html) is otherwise.

- Standardized how options are named, i.e. `future.<option>`. If you
  used any future options previously, make sure to check they follow the
  above format.

### Globals

- All futures now validates globals by default (`globals = TRUE`).

## Version 0.10.0

CRAN release: 2015-12-31

### New Features

- Now `%<=%` can also assign to multi-dimensional list environments.

- Add
  [`futures()`](https://future.futureverse.org/reference/futures.md),
  [`values()`](http://hhoeflin.github.io/hdf5r/reference/factor_ext_functions.md)
  and
  [`resolved()`](https://future.futureverse.org/reference/resolved.md).

- Add [`resolve()`](https://future.futureverse.org/reference/resolve.md)
  to resolve futures in lists and environments.

- Now
  [`availableCores()`](https://future.futureverse.org/reference/re-exports.md)
  also acknowledges the number of CPUs allotted by Slurm.

- CLEANUP: Now the internal future variable created by `%<=%` is removed
  when the future variable is resolved.

### Bug Fixes

- `futureOf(envir = x)` did not work properly when `x` was a list
  environment.

## Version 0.9.0

CRAN release: 2015-12-12

### New Features

- ROBUSTNESS: Now values of environment variables are trimmed before
  being parsed.

- ROBUSTNESS: Add reproducibility test for random number generation
  using Pierre L’Ecuyer’s RNG stream regardless of how futures are
  evaluated, e.g. eager, lazy and multicore.

### Globals

- Now globals (“unknown” variables) are identified using the new
  `findGlobals(..., method = "ordered")` in **globals** (\> 0.5.0) such
  that a global variable preceding a local variable with the same name
  is properly identified and exported/frozen.

### Documentation

- Updated vignette on common issues with the case where a global
  variable is not identified because it is hidden by an element
  assignment in the future expression.

### Bug Fixes

- Errors occurring in multicore futures could prevent further multicore
  futures from being created.

## Version 0.8.2

CRAN release: 2015-10-14

### Bug Fixes

- Globals that were copies of package objects were not exported to the
  future environments.

- The **future** package had to be attached or
  [`future::future()`](https://future.futureverse.org/reference/future.md)
  had to be imported, if `%<=%` was used internally in another package.
  Similarly, it also had to be attached if multicore futures where used.

## Version 0.8.1

CRAN release: 2015-10-05

### Documentation

- Added vignette ‘Futures in R: Common issues with solutions’.

### Globals

- `eager()` and
  [`multicore()`](https://future.futureverse.org/reference/multicore.md)
  gained argument `globals`, where `globals = TRUE` will validate that
  all global variables identified can be located already before the
  future is created. This provides the means for providing the same
  tests on global variables with eager and multicore futures as with
  lazy futures.

### Bug Fixes

- `lazy(sum(x, ...), globals = TRUE)` now properly passes `...` from the
  function from which the future is setup. If not called within a
  function or called within a function without `...` arguments, an
  informative error message is thrown.

## Version 0.8.0

CRAN release: 2015-09-07

### New Features

- `plan("default")` resets to the default strategy, which is synchronous
  eager evaluation unless option `future_plan` or environment variable
  `R_FUTURE_PLAN` has been set.

- `availableCores("mc.cores")` returns `getOption("mc.cores") + 1L`,
  because option `mc.cores` specifies “allowed number of *additional* R
  processes” to be used in addition to the main R process.

### Bug Fixes

- `plan(future::lazy)` and similar gave errors.

## Version 0.7.0

CRAN release: 2015-07-14

### New Features

- [`multicore()`](https://future.futureverse.org/reference/multicore.md)
  gained argument `maxCores`, which makes it possible to use for
  instance `plan(multicore, maxCores = 4L)`.

- Add `availableMulticore()` \[from (in-house) **async** package\].

### Documentation

- More colorful `demo("mandelbrot", package = "future")`.

### Bug Fixes

- ROBUSTNESS:
  [`multicore()`](https://future.futureverse.org/reference/multicore.md)
  blocks until one of the CPU cores is available, iff all are currently
  occupied by other multicore futures.

- `old <- plan(new)` now returns the old plan/strategy (was the newly
  set one).

## Version 0.6.0

CRAN release: 2015-06-19

### New Features

- Add multicore futures, which are futures that are resolved
  asynchronously in a separate process. These are only supported on
  Unix-like systems, but not on Windows.

## Version 0.5.1

### New Features

- Eager and lazy futures now records the result internally such that the
  expression is only evaluated once, even if their error values are
  requested multiple times.

- Eager futures are always created regardless of error or not.

- All `Future` objects are environments themselves that record the
  expression, the call environment and optional variables.

## Version 0.5.0

### Globals

- `lazy()` “freezes” global variables at the time when the future is
  created. This way the result of a lazy future is more likely to be the
  same as an ‘eager’ future. This is also how globals are likely to be
  handled by asynchronous futures.

## Version 0.4.2

### New Features

- [`plan()`](https://future.futureverse.org/reference/plan.md) records
  the call.

### Documentation

- Added `demo("mandelbrot", package = "future")`, which can be re-used
  by other future packages.

## Version 0.4.1

### New Features

- Added [`plan()`](https://future.futureverse.org/reference/plan.md).

- Added eager future - useful for troubleshooting.

## Version 0.4.0

- Distilled Future API from (in-house) **async** package.
