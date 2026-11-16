library(OpenPBPK)
stopifnot(requireNamespace("deSolve"),requireNamespace("PKNCA"))
for(name in openpbpk_list_models()$model) {
 model <- openpbpk_load_model(name)
 for(route in c("iv","oral")) {
  result <- openpbpk_simulate(model,route=route)
  stopifnot(all(openpbpk_validate(result)$passed))
 }
}
cat("All model configurations compile; route mass/positivity/flow checks passed.\n")
