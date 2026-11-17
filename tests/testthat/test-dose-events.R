test_that("sparse output includes off-grid doses and the post-dose state at the horizon", {
 times <- c(3-5e-10, 3, 6-5e-10, 6)
 for (model in list(minimal, whole)) {
   result <- openpbpk_simulate_iv(model,n=3,interval=3,end=6,delta=4,
                                times=times[c(1,3)],dense=FALSE)
   data <- result$data
   at <- match(times,data$time)
   expect_false(anyNA(at))
   expect_equal(data$Mass[at],c(100,200,200,300),tolerance=1e-9)
   params <- openpbpk_parameters(model)
   volume <- if (model$structure=="minimal") params$V_blood else params$V_ven
   jumps <- data$C_plasma[at[c(2,4)]]-data$C_plasma[at[c(1,3)]]
   expect_equal(jumps,rep(100/(volume*params$BP),2),tolerance=1e-8)
   expect_true(all(openpbpk_validate(result)$passed))
 }
})

test_that("decimal dose times retain distinct observations immediately before a dose", {
 times <- c(.3-2^-54,.3)
 for (dense in c(FALSE,TRUE)) {
   result <- openpbpk_simulate_oral(minimal,n=4,interval=.1,end=.3,
                                  times=times,dense=dense)
   expect_identical(result$dosing_times,c(0,.1,.2,.3))
   expect_identical(tail(result$data$time,2),times)
   expect_identical(anyDuplicated(result$data$time),0L)
   at <- match(times,result$data$time)
   expect_equal(result$data$Mass[at],c(300,400),tolerance=1e-9)
   expect_equal(diff(result$data$DEPOT[at]),100,tolerance=1e-9)
   expect_true(all(openpbpk_validate(result)$passed))
 }
 expect_error(openpbpk_simulate(minimal,n=4,interval=.1,end=.3-5e-10),
              "Last dose exceeds simulation end")
})

test_that("sparse output includes completed infusion ends within the horizon", {
 result <- openpbpk_simulate_iv(minimal,n=3,interval=.3,infusion=.1,
                              end=.65,delta=1,dense=FALSE)
 expect_identical(result$data$time,c(0,.1,.3,.4,.6,.65))
 expect_equal(result$data$Mass,c(0,100,100,200,200,250),tolerance=1e-9)
 expect_true(all(openpbpk_validate(result)$passed))

 adjacent <- openpbpk_simulate_iv(whole,n=3,interval=.1,infusion=.1,
                                 end=.3,delta=1,dense=FALSE)
 expect_identical(adjacent$data$time,c(0,.1,.2,.3))
 expect_equal(adjacent$data$Mass,c(0,100,200,300),tolerance=1e-9)
 expect_true(all(openpbpk_validate(adjacent)$passed))
})
