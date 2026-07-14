%let data = meps_chapter2;

data &data;
	set h201;
	if AGE17X>= 18;
	if HIBPDX<0 then delete;
	if CHDDX<0 then delete;
	if STRKDX<0 then delete;
	if EMPHDX<0 then delete;
	if CHBRON31<0 then delete;
	if CHOLDX<0 then delete;
	if CANCERDX<0 then delete;
	if DIABDX<0 then delete;
	if JTPAIN31<0 then delete;
	if ARTHDX<0 then delete;
	if ASTHDX<0 then delete;
	if (AGE17X >= 18 and AGE17X < 25) then AGE_18_24 = 1; else AGE_18_24 = 0;
	if (AGE17X >= 25 and AGE17X < 35) then AGE_25_34 = 1; else AGE_25_34 = 0;
	if (AGE17X >= 35 and AGE17X < 45) then AGE_35_44 = 1; else AGE_35_44 = 0;
	if (AGE17X >= 45 and AGE17X < 55) then AGE_45_54 = 1; else AGE_45_54 = 0;
	if (AGE17X >= 55 and AGE17X < 65) then AGE_55_64 = 1; else AGE_55_64 = 0;
	if (AGE17X >= 65 and AGE17X < 75) then AGE_65_74 = 1; else AGE_65_74 = 0;
	if (AGE17X >= 75 and AGE17X <= 85) then AGE_75_85 = 1; else AGE_75_85 = 0;
	if SEX=2 then MALE=0; else if SEX = 1 then MALE=1;
	if RACETHX=1 then RACE_HISPANIC=1; else RACE_HISPANIC=0;
	if RACETHX=2 then RACE_WHITE=1; else RACE_WHITE=0;
	if RACETHX=3 then RACE_BLACK=1; else RACE_BLACK=0;
	if RACETHX=4 OR RACETHX=5 then RACE_OTHER=1; else RACE_OTHER=0;
	if REGION17=1 then REGION_NORTHEAST=1; else REGION_NORTHEAST=0;
	if REGION17=2 then REGION_MIDWEST=1; else REGION_MIDWEST=0;
	if REGION17=3 then REGION_SOUTH=1; else REGION_SOUTH=0;
	if REGION17=4 then REGION_WEST=1; else REGION_WEST=0;
	if HIBPDX=2 then HIBP=0; else if HIBPDX=1 then HIBP=1;
	if CHDDX=2 then CHD=0; else if CHDDX=1 then CHD=1;
	if STRKDX=2 then STRK=0; else if STRKDX=1 then STRK=1;
	if EMPHDX=2 then EMPH=0; else if EMPHDX=1 then EMPH=1;
	if CHBRON31=2 then CHBRON=0; else if CHBRON31=1 then CHBRON=1;
	if CHOLDX=2 then CHOL=0; else if CHOLDX=1 then CHOL=1;
	if CANCERDX=2 then CANCER=0; else if CANCERDX=1 then CANCER=1;
	if DIABDX=2 then DIAB=0; else if DIABDX=1 then DIAB=1;
	if JTPAIN31=2 then JTPAIN=0; else if JTPAIN31=1 then JTPAIN=1;
	if ARTHDX=2 then ARTH=0; else if ARTHDX=1 then ARTH=1;
	if ASTHDX=2 then ASTH=0; else if ASTHDX=1 then ASTH=1;
	if IPDIS17>=1 then IPDIS=1; else if IPDIS17=0 then IPDIS=0;
	if TOTEXP17>0 then BTOTEXP17 = 1; else if TOTEXP17=0 then BTOTEXP17 = 0;
	FAMID=put(duid, z5.)||trim(FAMIDYR);
	if TOTEXP17>0;
	LOGTOTEXP17 = log(TOTEXP17);
run;

*1. Log-Normal model on positive-cost data (representative covariate subset);
title "Log Normal distribution on positive-cost data";
proc nlmixed data=&data;

	*Define initial values;
	parms 	b0=6.8363 b1_hibp=0.1513 b1_diab=0.5711 b1_cancer=0.3390
			b2=-0.2548 b6=2.1109
			d0=0 d1_hibp=0 d1_diab=0 d1_cancer=0 d2=0 d6=0;

	*Location;
	mu = b0 + b1_hibp*HIBP + b1_diab*DIAB + b1_cancer*CANCER + b2*MALE + b6*IPDIS;

	*Scale (heteroscedasticity);
	sigma = exp((d0 + d1_hibp*HIBP + d1_diab*DIAB + d1_cancer*CANCER + d2*MALE + d6*IPDIS)/2);

	*Log-normal log-likelihood via the normal pdf of standardized log-cost;
	z = (LOG(TOTEXP17) - mu) / sigma;
	pdf_normal = pdf('normal', z);
	loglik = log((pdf_normal/(sigma*TOTEXP17)));

	*Expected Value;
	E_y = exp(mu + sigma**2/2);

	*Fit the model above;
	model TOTEXP17~general(loglik);

	*Marginal Effects on the original cost scale;
	estimate "marginal effect-HIBP"   exp(b0+b1_hibp+exp((d0+d1_hibp)/2)**2/2)-exp(b0+exp(d0/2)**2/2);
	estimate "marginal effect-DIAB"   exp(b0+b1_diab+exp((d0+d1_diab)/2)**2/2)-exp(b0+exp(d0/2)**2/2);
	estimate "marginal effect-CANCER" exp(b0+b1_cancer+exp((d0+d1_cancer)/2)**2/2)-exp(b0+exp(d0/2)**2/2);
	estimate "marginal effect-MALE"   exp(b0+b2+exp((d0+d2)/2)**2/2)-exp(b0+exp(d0/2)**2/2);
	estimate "marginal effect-IPDIS"  exp(b0+b6+exp((d0+d6)/2)**2/2)-exp(b0+exp(d0/2)**2/2);
run;
