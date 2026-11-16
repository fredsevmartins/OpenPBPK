library(OpenPBPK)
grDevices::pdf(tempfile(fileext=".pdf"))
for(f in list.files("examples",pattern="^[a-z].*[.]R$",full.names=TRUE)) {
 cat("Running extended",f,"\n")
 source(f,local=new.env(parent=globalenv()))
}
grDevices::dev.off()
cat("Five extended examples passed\n")
