.scenario_versions <- function() {
 list(OpenPBPK=as.character(utils::packageVersion("OpenPBPK")),
      mrgsolve=as.character(utils::packageVersion("mrgsolve")),
      R=as.character(getRversion()))
}

#' Write a simulation as a portable JSON scenario
#' @export
openpbpk_write_scenario <- function(result, file, window=result$exposure_window) {
 if (!inherits(result,"openpbpk_result")) stop("Supply a simulation result")
 if (!is.null(window)) .check_window(window, range(result$data$time))
 physiology <- result$model$physiology
 physiology$volumes <- as.list(physiology$volumes)
 physiology$flows <- as.list(physiology$flows)
 physiology$transformed_parameters <- as.list(physiology$transformed_parameters)
 dosing <- result$dosing
 dosing["times"] <- list(if (length(dosing$times)) as.list(unname(dosing$times)) else NULL)
 provenance <- openpbpk_provenance(result$model)[c("parameter","classification","source","uncertainty_cv")]
 versions <- utils::modifyList(.scenario_versions(), as.list(result$versions))
 payload <- list(schema_version=1L, units=result$units, versions=versions,
                 model=result$model$name, compound=result$model$compound,
                 parameter_provenance=provenance, physiology=physiology,
                 dosing=dosing, solver=result$solver, window_h=window)
 if (!is.null(result$model$kinetics)) {
   payload$schema_version <- 2L
   payload$kinetics <- result$model$kinetics
 }
 jsonlite::write_json(payload,file,pretty=TRUE,auto_unbox=TRUE,na="null",null="null",digits=17)
 invisible(file)
}

.scenario_fields <- function(value, fields, name) {
 if (!is.list(value) || anyDuplicated(names(value)) || length(value) != length(fields) ||
     !setequal(names(value),fields))
   stop(name, " must contain these fields: ", paste(fields, collapse=", "))
}

#' Run a portable JSON scenario in the current R session
#' @export
openpbpk_read_scenario <- function(file) {
 x <- jsonlite::read_json(file, simplifyVector=TRUE)
 if (is.numeric(x$schema_version) && length(x$schema_version)==1 && isTRUE(x$schema_version==2) && is.null(x$kinetics))
   stop("Unsupported scenario schema_version 2 without kinetics")
 .scenario_fields(x, c("schema_version","units","versions","model","compound","parameter_provenance",
                       "physiology","dosing","solver","window_h",if (identical(x$schema_version,2L) || identical(x$schema_version,2)) "kinetics"), "Scenario")
 if (!is.numeric(x$schema_version) || length(x$schema_version)!=1 || !x$schema_version %in% 1:2)
   stop("Unsupported scenario schema_version")
 units <- list(time="h",amount="mg",concentration="mg/L",exposure="mg*h/L")
 if (!identical(x$units[names(units)], units)) stop("Scenario units must be h, mg, mg/L and mg*h/L")
 if (!is.character(x$model) || length(x$model) != 1L || !x$model %in% names(.registry))
   stop("Unknown scenario model")
 .scenario_fields(x$dosing,c("dose","route","interval","n","infusion","end","delta","times","dense"),"dosing")
 .scenario_fields(x$solver,c("rtol","atol"),"solver")
 if (!is.character(x$dosing$route) || length(x$dosing$route) != 1L ||
     !x$dosing$route %in% c("iv","oral")) stop("dosing.route must be iv or oral")
 .scalar(x$dosing$dose,"dosing.dose (mg)")
 .scalar(x$dosing$infusion,"dosing.infusion (h)")
 for (field in c("interval","end","delta"))
   .scalar(x$dosing[[field]],paste0("dosing.",field," (h)"),strict=TRUE)
 if (!is.null(x$window_h)) .check_window(x$window_h,c(0,x$dosing$end))

 model <- openpbpk_load_model(x$model)
 if (x$schema_version==2) model <- openpbpk_set_kinetics(model,x$kinetics)
 .scenario_fields(x$compound,names(model$compound),"compound")
 if (is.null(x$compound$solubility)) x$compound$solubility <- NA_real_
 for (field in c("name","provenance")) {
   value <- x$compound[[field]]
   if (!is.character(value) || length(value) != 1L || is.na(value))
     stop("compound.",field," must be a string")
 }
 for (field in .compound_metadata(model$compound)$parameter) {
   value <- x$compound[[field]]
   if (!is.numeric(value) || length(value) != 1L ||
       (!is.finite(value) && !(field=="solubility" && is.na(value))))
     stop("compound.",field," must be a finite number (solubility may be null)")
 }
 model$compound <- x$compound
 p <- x$physiology
 reference <- model$physiology
 .scenario_fields(p, c(names(reference),"transformed_parameters",
                     intersect("scenario",names(p))), "physiology")
 for (field in c("volumes","flows")) {
   .scenario_fields(p[[field]],names(reference[[field]]),paste0("physiology.",field))
   if (!all(vapply(p[[field]], function(value) is.numeric(value) && length(value)==1L &&
                   is.finite(value), logical(1))))
     stop("physiology.",field," must contain finite values in ",if (field=="volumes") "L" else "L/h")
   p[[field]] <- unlist(p[[field]][names(reference[[field]])])
 }
 for (field in c("blood_volume","cardiac_output","gfr","blood_arterial_fraction"))
   .scalar(p[[field]],paste0("physiology.",field))
 p$transformed_parameters <- as.character(p$transformed_parameters)
 model$physiology <- p

 metadata <- .compound_metadata(model$compound)
 provenance <- x$parameter_provenance
 if (!is.data.frame(provenance)) stop("parameter_provenance must be an array of parameter records")
 .scenario_fields(provenance,c("parameter","classification","source","uncertainty_cv"),"parameter_provenance")
 if (anyDuplicated(provenance$parameter) || !setequal(provenance$parameter,metadata$parameter))
   stop("parameter_provenance must include each compound parameter once")
 order <- match(metadata$parameter,provenance$parameter)
 for (field in c("classification","source","uncertainty_cv"))
   metadata[[field]] <- provenance[[field]][order]
 if (!is.character(metadata$classification) ||
     any(!metadata$classification %in% c("assumed illustrative","observed","literature-derived","estimated")) ||
     !is.character(metadata$source) || anyNA(metadata$source))
   stop("parameter_provenance must include a valid classification and source for every parameter")
 cv <- metadata$uncertainty_cv
 if (!(is.numeric(cv) || all(is.na(cv))) || any(!is.na(cv) & (!is.finite(cv) | cv < 0)))
   stop("parameter_provenance.uncertainty_cv must contain nonnegative numbers or null")
 metadata$uncertainty_cv <- as.numeric(cv)
 model$parameter_metadata <- metadata

 .scenario_fields(x$versions,names(.scenario_versions()),"versions")
 current <- .scenario_versions()
 changed <- names(current)[!vapply(names(current), function(name)
   identical(x$versions[[name]], current[[name]]), logical(1))]
 if (length(changed))
   warning("Scenario recorded different versions of ", paste(changed,collapse=", "), call.=FALSE)
 result <- do.call(openpbpk_simulate,c(list(model=model),x$dosing,x$solver))
 result$exposure_window <- x$window_h
 result
}
