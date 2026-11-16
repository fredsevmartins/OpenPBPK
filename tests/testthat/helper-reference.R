# Independent network implementation: assemble directed blood transport edges
# rather than transcribe the C++ derivative expressions.
whole_reference <- function(model, times, route, dose=100) {
 p<-openpbpk_parameters(model)
 tissues<-c("lung","liver","kidney","muscle","adipose","brain","gut","rest")
 states<-c("art","ven",tissues,"depot","elim_h","elim_r","loss","auc_plasma")
 initial<-stats::setNames(rep(0,length(states)),states)
 initial[if(route=="iv") "ven" else "depot"]<-dose
 rhs<-function(time,a,parms) {
  concentration<-a[c("art","ven",tissues)]/unlist(p[paste0("V_",c("art","ven",tissues))])
  names(concentration)<-c("art","ven",tissues)
  concentration[tissues]<-concentration[tissues]*p$BP/unlist(p[paste0("K_",tissues)])
  edges<-rbind(c("ven","lung","CO"),c("lung","art","CO"),c("art","liver","hepatic_artery"),
    c("art","gut","gut"),c("gut","liver","gut"),c("liver","ven","liver_total"))
  for(t in c("kidney","muscle","adipose","brain","rest"))
   edges<-rbind(edges,c("art",t,t),c(t,"ven",t))
  flows<-c(unlist(p[grep("^Q_",names(p))]),Q_liver_total=p$Q_gut+p$Q_hepatic_artery)
  derivative<-stats::setNames(rep(0,length(a)),names(a))
  for(j in seq_len(nrow(edges))) {
   from<-edges[j,1];to<-edges[j,2]
   transfer<-flows[[paste0("Q_",edges[j,3])]]*concentration[[from]]
   derivative[from]<-derivative[from]-transfer;derivative[to]<-derivative[to]+transfer
  }
  h<-p$fu*p$CLint*a[["liver"]]/p$V_liver/p$K_liver
  r<-(p$fu*p$GFR+p$CLrenal)*a[["kidney"]]/p$V_kidney/p$K_kidney
  derivative["liver"]<-derivative["liver"]-h+p$ka*a["depot"]*p$fa*p$fg
  derivative["kidney"]<-derivative["kidney"]-r
  derivative["depot"]<--p$ka*a["depot"]
  derivative[c("elim_h","elim_r","loss")]<-c(h,r,p$ka*a["depot"]*(1-p$fa*p$fg))
  derivative["auc_plasma"]<-a[["ven"]]/p$V_ven/p$BP
  list(derivative)
 }
 as.data.frame(deSolve::ode(initial,times=times,func=rhs,parms=NULL,rtol=1e-10,atol=1e-12))
}
