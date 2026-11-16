library(OpenPBPK)
files <- sort(list.files("examples",pattern="^PBPK-[0-9]+[.]R$",full.names=TRUE))
stopifnot(length(files)==30L)
grDevices::pdf(tempfile(fileext=".pdf"))
for(f in files) {
 cat("Running",f,"\n")
 source(f,local=new.env(parent=globalenv()))
}
grDevices::dev.off()
cat("30 examples passed\n")
