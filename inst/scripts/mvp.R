# Run with Rscript from a checkout or from the installed package's scripts folder.
usage <- function() {
  cat(
    "Usage:\n",
    "  Rscript inst/scripts/mvp.R theophylline --out=DIR\n",
    "  Rscript inst/scripts/mvp.R illustrative --out=DIR --model=MODEL --route=ROUTE\n",
    "      [--dose-mg=100] [--end-h=48] [--delta-h=0.1]\n",
    "      [--n=1] [--interval-h=24] [--infusion-h=0]\n",
    "      [--window-start-h=0 --window-end-h=24]\n",
    "  Rscript inst/scripts/mvp.R replay --scenario=FILE --out=DIR\n",
    "  Rscript inst/scripts/mvp.R compare --reference=FILE --candidate=FILE\n",
    "      --window-start-h=0 --window-end-h=24 --out=DIR\n",
    "\nModels: minimal_pbpk, whole_body. Routes: oral, iv.\n",
    "DIR must be a new output directory.\n",
    sep = ""
  )
}

parse_options <- function(args, defaults) {
  if (any(!grepl("^--[a-z-]+=", args))) stop("Use --name=value for each option.")
  keys <- sub("^--([^=]+)=.*$", "\\1", args)
  values <- sub("^[^=]+=", "", args)
  if (anyDuplicated(keys)) stop("Each option may be supplied once.")
  unknown <- setdiff(keys, names(defaults))
  if (length(unknown)) stop("Unknown option --", paste(unknown, collapse = ", --"))
  if (any(!nzchar(values))) stop("Each option needs a value.")
  defaults[keys] <- as.list(values)
  defaults
}

numeric_option <- function(options, name) {
  value <- suppressWarnings(as.numeric(options[[name]]))
  if (length(value) != 1L || !is.finite(value)) stop("--", name, " must be a finite number.")
  value
}

exposure_window <- function(options, required=FALSE) {
  start <- options[["window-start-h"]]
  end <- options[["window-end-h"]]
  if (!required && is.null(start) && is.null(end)) return(NULL)
  if (is.null(start) || is.null(end)) stop("Supply both --window-start-h and --window-end-h.")
  c(numeric_option(options,"window-start-h"), numeric_option(options,"window-end-h"))
}

scenario_result <- function(options, field) {
  if (is.null(options[[field]])) stop("Supply --", field, "=FILE.")
  openpbpk_read_scenario(options[[field]])
}

illustrative_result <- function(options) {
  if (is.null(options$model) || !options$model %in% openpbpk_list_structures()$model)
    stop("--model must be minimal_pbpk or whole_body.")
  if (is.null(options$route) || !options$route %in% c("iv", "oral"))
    stop("--route must be iv or oral.")
  protocol <- openpbpk_protocol(
    dose = numeric_option(options, "dose-mg"),
    route = options$route,
    n = numeric_option(options, "n"),
    interval = numeric_option(options, "interval-h"),
    infusion = numeric_option(options, "infusion-h")
  )
  openpbpk_run(openpbpk_load_model(options$model), protocol,
    end = numeric_option(options, "end-h"), delta = numeric_option(options, "delta-h"))
}

main <- function(args) {
  if (!length(args) || identical(args, "--help")) {
    usage()
    return(invisible(NULL))
  }
  case <- args[[1]]
  defaults <- switch(case,
    theophylline = list(out = NULL),
    illustrative = list(out = NULL, model = NULL, route = NULL,
      "dose-mg" = 100, "end-h" = 48, "delta-h" = 0.1, n = 1,
      "interval-h" = 24, "infusion-h" = 0, "window-start-h" = NULL, "window-end-h" = NULL),
    replay = list(out = NULL, scenario = NULL),
    compare = list(out = NULL, reference = NULL, candidate = NULL,
      "window-start-h" = NULL, "window-end-h" = NULL),
    stop("Choose theophylline, illustrative, replay or compare. See --help.")
  )
  options <- parse_options(args[-1], defaults)
  if (is.null(options$out)) stop("Supply --out=DIR.")
  output <- sub("/+$", "", path.expand(options$out))
  if (!nzchar(output) || file.exists(output)) stop("--out must name a new directory.")
  parent <- dirname(output)

  library(OpenPBPK)
  result <- profiles <- checks <- window <- NULL
  if (case == "theophylline") {
    result <- openpbpk_benchmark()
    profiles <- result$data
    names(profiles)[match(c("time", "concentration", "predicted", "residual"), names(profiles))] <-
      c("time_h", "observed_serum_mg_L", "predicted_plasma_mg_L", "residual_mg_L")
    metrics <- result$metrics
    names(metrics)[match(c("RMSE", "bias"), names(metrics))] <- c("RMSE_mg_L", "bias_mg_L")
    notes <- c("Compound: theophylline.", result$source, result$limitations)
  } else if (case == "compare") {
    window <- exposure_window(options, required=TRUE)
    scenarios <- list(reference=scenario_result(options,"reference"),
                      candidate=scenario_result(options,"candidate"))
    metrics <- openpbpk_compare_metrics(scenarios, window)
    notes <- c(
      sprintf("Shared exposure window: %g to %g h.", window[1], window[2]),
      "At an IV bolus boundary, use post-dose plasma at the start and pre-dose plasma at the end.",
      "AUC (mg*h/L) is integrated by the ODE. Cmax (mg/L) and Tmax (h) are sampled.",
      "See nca_converged and relative_discrepancy for sampled AUC diagnostics."
    )
  } else {
    if (case == "replay") {
      result <- scenario_result(options,"scenario")
      window <- result$exposure_window
    } else {
      window <- exposure_window(options)
      result <- illustrative_result(options)
    }
    protocol <- result$dosing
    profiles <- data.frame(time_h = result$data$time, plasma_mg_L = result$data$C_plasma)
    metrics <- openpbpk_metrics(result, window=window)
    checks <- openpbpk_validate(result)
    notes <- c(
      "Reference adult physiology. For research and education.",
      paste("Compound:", result$model$compound$name),
      paste("Compound provenance:", result$model$compound$provenance),
      sprintf("Model: %s. Route: %s.", result$model$name, protocol$route),
      sprintf("Dose: %g mg per administration. Administration times (h): %s.",
        protocol$dose, paste(result$dosing_times, collapse = ", ")),
      sprintf("Infusion duration: %g h. Regular output step: %g h, plus event and dense times.",
        protocol$infusion, result$dosing$delta),
      "AUC (mg*h/L) is integrated by the ODE over the reported window. Cmax (mg/L) and Tmax (h) are sampled."
    )
    if (!is.null(window)) {
      notes <- c(notes, "At an IV bolus boundary, use post-dose plasma at the start and pre-dose plasma at the end.")
    }
    if (isFALSE(metrics$nca_converged)) {
      notes <- c(notes, sprintf("Sampled NCA AUC differs from ODE AUC by %.1f%%.",
        100 * metrics$relative_discrepancy))
    }
  }

  if (!dir.exists(parent) && !dir.create(parent, recursive = TRUE))
    stop("Could not create output parent directory.")
  staging <- tempfile(".openpbpk-", tmpdir = parent)
  if (!dir.create(staging)) stop("Could not stage output files.")
  on.exit(unlink(staging, recursive = TRUE), add = TRUE)
  if (!is.null(profiles))
    utils::write.csv(profiles, file.path(staging, "profiles.csv"), row.names = FALSE)
  utils::write.csv(metrics, file.path(staging, "metrics.csv"), row.names = FALSE)
  if (!is.null(checks)) {
    utils::write.csv(checks, file.path(staging, "checks.csv"), row.names = FALSE)
    openpbpk_write_scenario(result, file.path(staging, "scenario.json"), window=window)
  }
  writeLines(notes, file.path(staging, "notes.txt"))
  if (!is.null(result)) ggplot2::ggsave(file.path(staging, "profile.png"), openpbpk_plot(result),
    width = if (case == "theophylline") 10 else 7, height = if (case == "theophylline") 7 else 4,
    dpi = 150)
  if (file.exists(output) || !file.rename(staging, output))
    stop("Could not move results to --out. Supply a new output directory.")

  cat(paste(notes, collapse = "\n"), "\n\n", sep = "")
  print(metrics, row.names = FALSE)
  if (!is.null(checks)) print(checks, row.names = FALSE)
  cat("\nResults saved in ", normalizePath(output), "\n", sep = "")
  if (!is.null(checks) && !all(checks$passed)) stop("Numerical checks failed. See checks.csv.")
}

tryCatch(main(commandArgs(trailingOnly = TRUE)), error = function(error) {
  message("OpenPBPK: ", conditionMessage(error))
  quit(status = 1L)
})
