library(OpenPBPK)
b <- openpbpk_benchmark()
print(b$metrics)
print(b$limitations)
print(openpbpk_plot(b))
# Optional reproducible calibration using ONLY subjects 2,3,4,5,6,8:
# refitted <- openpbpk_benchmark(refit=TRUE,output_dir="reports/theophylline-refit")
