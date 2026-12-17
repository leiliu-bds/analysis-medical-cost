#############
sessionInfo()
library(haven)
library(dplyr)
library(ggplot2)
library(janitor)
#install.packages("quantreg")
library(quantreg)
library(lqmm)

#################################################################################

#Load data
meps = read_sas("..../h201.sas7bdat")/* Note: You can modify the "..." to specify the desired directory path for MEPS data */

meps_adult = as.data.frame(meps) %>% #31880
  filter(AGE17X>=18) %>% #23529
  mutate(BTOTEXP17 = ifelse(TOTEXP17>0,1,0),
         FAMID = paste0(DUID,FAMIDYR))%>%
  arrange(FAMID)%>%
  filter(HIBPDX>=0 & CHDDX>=0 & STRKDX>=0 & EMPHDX>=0 & CHBRON31>=0 & CHOLDX>=0 & 
           CANCERDX>=0 & DIABDX>=0 & JTPAIN31>=0 & ARTHDX>=0 & ASTHDX>=0)%>% #22613
  mutate(HIBP = ifelse(HIBPDX == 2, 0, 1),
         CHD = ifelse(CHDDX == 2, 0, 1),
         STRK = ifelse(STRKDX == 2, 0, 1),
         EMPH = ifelse(EMPHDX == 2, 0, 1),
         CHBRON = ifelse(CHBRON31 == 2, 0, 1),
         CHOL = ifelse(CHOLDX == 2, 0, 1),
         CANCER = ifelse(CANCERDX == 2, 0, 1),
         DIAB = ifelse(DIABDX == 2, 0, 1),
         JTPAIN = ifelse(JTPAIN31 == 2, 0, 1),
         ARTH = ifelse(ARTHDX == 2, 0, 1),
         ASTH = ifelse(ASTHDX == 2, 0, 1),
         
         MALE = ifelse(SEX == 2, 0, 1),
         RACE_HISPANIC = ifelse(RACETHX == 1, 1, 0),
         RACE_BLACK = ifelse(RACETHX == 3, 1, 0),
         RACE_OTHER = ifelse(RACETHX == 4 | RACETHX == 5, 1, 0),
         IPDIS = ifelse(IPDIS17 >= 1, 1, 0),
         
         AGE_18_24 = ifelse(AGE17X >= 18 & AGE17X < 25, 1, 0),
         AGE_25_34 = ifelse(AGE17X >= 25 & AGE17X < 35, 1, 0),
         AGE_35_44 = ifelse(AGE17X >= 35 & AGE17X < 45, 1, 0),
         AGE_45_54 = ifelse(AGE17X >= 45 & AGE17X < 55, 1, 0),
         AGE_65_74 = ifelse(AGE17X >= 65 & AGE17X < 75, 1, 0),
         AGE_75_85 = ifelse(AGE17X >= 75 & AGE17X <= 85, 1, 0),
         
         REGION_NORTHEAST = ifelse(REGION17 == 1, 1, 0),
         REGION_MIDWEST = ifelse(REGION17 == 2, 1, 0),
         REGION_WEST = ifelse(REGION17 == 4, 1, 0))


meps_positive = meps_adult%>%filter(TOTEXP17>0)
meps_positive_noip = meps_adult%>%
  filter(TOTEXP17>0 & IPDIS==0)%>%
  mutate(LOGTOTEXP17 = log(TOTEXP17))

################################################################################# 
################################################################################# 

set.seed(12345)
setwd("...")

control_settings <- lqmmControl(
  LP_tol_ll = 1e-3,
  LP_max_iter = 1000,
  UP_tol = 1e-5,
  UP_max_iter = 500
)

################################################################################# 
################################################################################# 

## τ = 0.25
fit.t25 = lqmm(
  LOGTOTEXP17 ~ HIBP + CHD + STRK + EMPH + CHBRON + CHOL +
    CANCER + DIAB + JTPAIN + ARTH + ASTH + MALE +
    RACE_HISPANIC + RACE_BLACK + RACE_OTHER +
    AGE_18_24 + AGE_25_34 + AGE_35_44 + AGE_45_54 +
    AGE_65_74 + AGE_75_85 + REGION_NORTHEAST +
    REGION_MIDWEST + REGION_WEST,
  random = ~ 1,
  group  = FAMID,
  tau    = 0.25,
  data   = meps_positive_noip,
  control = control_settings
)


#Bootstrap SE
boot.t25 = boot(fit.t25, R = 25, seed = 12345, startQR = FALSE)
summary(boot.t25)


# Save bootstrap output including parameter, SE and P
fit.t25.summary = as.data.frame(summary(boot.t25))
write.csv(
  fit.t25.summary,
  "lqmm_bootstrap_output_t25_noipdis.csv",
  row.names = FALSE
)


#Save bootstrap parameters
boot.t25.estimate = as.data.frame(unclass(boot.t25))
write.csv(boot.t25.estimate, 
          "lqmm_bootstrap_est_t25_noipdis.csv", 
          row.names = FALSE)


# Extract variance estimate (as numeric) of the random effects:
VarCorr(fit.t25)#0.7708085 


# Bootstrap SE of variance of the random effects
sd((boot.t25.estimate$reStruct1)^2)# 0.03507402


# Wald z-test for variance > 0
z_val = as.numeric(VarCorr(fit.t25))/sd((boot.t25.estimate$reStruct1)^2) 
2 * (1 - pnorm(abs(z_val)))#0

################################################################################
################################################################################

## τ = 0.50
fit.t50 = lqmm(
  LOGTOTEXP17 ~ HIBP + CHD + STRK + EMPH + CHBRON + CHOL +
    CANCER + DIAB + JTPAIN + ARTH + ASTH + MALE +
    RACE_HISPANIC + RACE_BLACK + RACE_OTHER +
    AGE_18_24 + AGE_25_34 + AGE_35_44 + AGE_45_54 +
    AGE_65_74 + AGE_75_85 + REGION_NORTHEAST +
    REGION_MIDWEST + REGION_WEST,
  random = ~ 1,
  group  = FAMID,
  tau    = 0.50,
  data   = meps_positive_noip,
  control = control_settings
)


#Bootstrap SE
boot.t50 = boot(fit.t50, R = 50, seed = 12345, startQR = FALSE)
summary(boot.t50)


# Save bootstrap output including parameter, SE and P
fit.t50.summary = as.data.frame(summary(boot.t50))
write.csv(
  fit.t50.summary,
  "lqmm_bootstrap_output_t50_noipdis.csv",
  row.names = FALSE
)


#Save bootstrap parameters
boot.t50.estimate = as.data.frame(unclass(boot.t50))
write.csv(boot.t50.estimate, 
          "lqmm_bootstrap_est_t50_noipdis.csv", 
          row.names = FALSE)


# Extract variance estimate (as numeric) of the random effects:
VarCorr(fit.t50)#4.930381e-32 
#Warning message:
#In covHandling(theta = theta_z, n = q, cov_name = cov_name, quad_type = type) :
#Not positive-definite variance-covariance of random effects.


# Bootstrap SE of variance of the random effects
sd((boot.t50.estimate$reStruct1)^2)# 0.02177067


# Wald z-test for variance > 0
z_val = as.numeric(VarCorr(fit.t50))  /  sd((boot.t50.estimate$reStruct1)^2
2 * (1 - pnorm(abs(z_val)))#1

################################################################################
################################################################################

## τ = 0.75
fit.t75 = lqmm(
  LOGTOTEXP17 ~ HIBP + CHD + STRK + EMPH + CHBRON + CHOL +
    CANCER + DIAB + JTPAIN + ARTH + ASTH + MALE +
    RACE_HISPANIC + RACE_BLACK + RACE_OTHER +
    AGE_18_24 + AGE_25_34 + AGE_35_44 + AGE_45_54 +
    AGE_65_74 + AGE_75_85 + REGION_NORTHEAST +
    REGION_MIDWEST + REGION_WEST,
  random = ~ 1,
  group  = FAMID,
  tau    = 0.75,
  data   = meps_positive_noip,
  control = control_settings
)


#Bootstrap SE
boot.t75 = boot(fit.t75, R = 50, seed = 12345, startQR = FALSE)
summary(boot.t75)


# Save bootstrap output including parameter, SE and P
fit.t75.summary = as.data.frame(summary(boot.t75))
write.csv(
  fit.t75.summary,
  "lqmm_bootstrap_output_t75_noipdis.csv",
  row.names = FALSE
)


#Save bootstrap parameters
boot.t75.estimate = as.data.frame(unclass(boot.t75))
write.csv(boot.t75.estimate, 
          "lqmm_bootstrap_est_t75_noipdis.csv", 
          row.names = FALSE)


# Extract variance estimate (as numeric) of the random effects:
VarCorr(fit.t75)#0.6063137 


# Bootstrap SE of variance of the random effects
sd((boot.t75.estimate$reStruct1)^2)#0.03515807


# Wald z-test for variance > 0
z_val = as.numeric(VarCorr(fit.t75))  / sd((boot.t75.estimate$reStruct1)^2)   
2 * (1 - pnorm(abs(z_val)))#0

################################################################################
################################################################################

## τ = 0.90
fit.t90 = lqmm(
  LOGTOTEXP17 ~ HIBP + CHD + STRK + EMPH + CHBRON + CHOL +
    CANCER + DIAB + JTPAIN + ARTH + ASTH + MALE +
    RACE_HISPANIC + RACE_BLACK + RACE_OTHER +
    AGE_18_24 + AGE_25_34 + AGE_35_44 + AGE_45_54 +
    AGE_65_74 + AGE_75_85 + REGION_NORTHEAST +
    REGION_MIDWEST + REGION_WEST,
  random = ~ 1,
  group  = FAMID,
  tau    = 0.90,
  data   = meps_positive_noip,
  control = control_settings
)


#Bootstrap SE
boot.t90 = boot(fit.t90, R = 50, seed = 12345, startQR = FALSE)
summary(boot.t90)


# Save bootstrap output including parameter, SE and P
fit.t90.summary = as.data.frame(summary(boot.t90))
write.csv(
  fit.t90.summary,
  "lqmm_bootstrap_output_t90_noipdis.csv",
  row.names = FALSE
)


#Save bootstrap parameters
boot.t90.estimate = as.data.frame(unclass(boot.t90))
write.csv(boot.t90.estimate, 
          "lqmm_bootstrap_est_t90_noipdis.csv", 
          row.names = FALSE)


# Extract variance estimate (as numeric) of the random effects:
VarCorr(fit.t90)#0.7898569 


# Bootstrap SE of variance of the random effects
sd((boot.t90.estimate$reStruct1)^2)# 0.03597856


# Wald z-test for variance > 0
z_val = as.numeric(VarCorr(fit.t90))/sd((boot.t90.estimate$reStruct1)^2)   
2 * (1 - pnorm(abs(z_val)))#0

################################################################################
################################################################################

## τ = 0.95
fit.t95 = lqmm(
  LOGTOTEXP17 ~ HIBP + CHD + STRK + EMPH + CHBRON + CHOL +
    CANCER + DIAB + JTPAIN + ARTH + ASTH + MALE +
    RACE_HISPANIC + RACE_BLACK + RACE_OTHER +
    AGE_18_24 + AGE_25_34 + AGE_35_44 + AGE_45_54 +
    AGE_65_74 + AGE_75_85 + REGION_NORTHEAST +
    REGION_MIDWEST + REGION_WEST,
  random = ~ 1,
  group  = FAMID,
  tau    = 0.95,
  data   = meps_positive_noip,
  control = control_settings
)


#Bootstrap SE
boot.t95 = boot(fit.t95, R = 50, seed = 12345, startQR = FALSE)
summary(boot.t95)


# Save bootstrap output including parameter, SE and P
fit.t95.summary = as.data.frame(summary(boot.t95))
write.csv(
  fit.t95.summary,
  "lqmm_bootstrap_output_t95_noipdis.csv",
  row.names = FALSE
)


#Save bootstrap parameters
boot.t95.estimate = as.data.frame(unclass(boot.t95))
write.csv(boot.t95.estimate, 
          "lqmm_bootstrap_est_t95_noipdis.csv", 
          row.names = FALSE)


# Extract variance estimate (as numeric) of the random effects:
VarCorr(fit.t95)#0.7507785 


# Bootstrap SE of variance of the random effects
sd((boot.t95.estimate$reStruct1)^2)# 0.1156056


# Wald z-test for variance > 0  (approximation only)
z_val = as.numeric(VarCorr(fit.t95))/ sd((boot.t95.estimate$reStruct1)^2)  
2 * (1 - pnorm(abs(z_val)))# 8.341683e-11
