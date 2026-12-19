$PROB
OpenPBPK minimal amount-based PBPK. Units mg, L, h. See docs/equations.md.
$PARAM
V_blood = 5.357499999999999,
V_liver = 1.7135999999999998,
V_kidney = 0.2933,
V_rest = 55.98635,
Q_liver = 87.00547554612946,
Q_kidney = 74.40187862122285,
Q_rest = 174.5917620104574,
fu = 0.1,
BP = 1,
CLint = 10,
Vmax = 0, Km = 1,
CLsec = 0, Freabs = 0,
Kgas = 0, Ktrans = 0,
Kdiss = 0, Dcap = 0,
Fmet = 0, MRatio = 1, Vmet = 1, CLmet = 0,
Fmet3 = 0, MRatio3 = 1, Vmet3 = 1, CLmet3 = 0,
Fmet2 = 0, MRatio2 = 1, Vmet2 = 1, CLmet2 = 0,
CLrenal = 0,
GFR = 7.499720981237627,
ka = 1,
fa = 1,
fg = 1,
K_liver = 2,
K_kidney = 2,
K_rest = 1
$CMT
BLOOD LIVER KIDNEY REST DEPOT DISS MET MET_OUT AUC_METABOLITE MET3 MET_OUT3 AUC_METABOLITE3 MET2 MET_OUT2 AUC_METABOLITE2 GI1 GI2 GI3 ELIM_H ELIM_R LOSS AUC_PLASMA AUC_LIVER AUC_KIDNEY AUC_REST
$ODE
double c_blood = BLOOD/V_blood;
double c_liver = LIVER/V_liver;
double c_kidney = KIDNEY/V_kidney;
double c_rest = REST/V_rest;
double b_liver = c_liver * BP/K_liver;
double b_kidney = c_kidney * BP/K_kidney;
double b_rest = c_rest * BP/K_rest;
double cuh = fu*c_liver/K_liver;
double eh = CLint*cuh + Vmax*cuh/(Km + fmax(0.0,cuh));
double er = (fu*(GFR+CLsec)*(1-Freabs) + CLrenal)*c_kidney/K_kidney;
double dissolution = Kdiss*fmin(fmax(0.0,DEPOT),fmax(0.0,Dcap-DISS));
double gastric = Kgas*(Kdiss>0 ? DISS : DEPOT);
double uptake = ka*(Kgas>0 ? GI1+GI2+GI3 : DEPOT);
double absorb = uptake*fa*fg;
double f_liver = Q_liver * (c_blood - b_liver);
double f_kidney = Q_kidney * (c_blood - b_kidney);
double f_rest = Q_rest * (c_blood - b_rest);
dxdt_BLOOD = -f_liver-f_kidney-f_rest;
dxdt_LIVER = f_liver + absorb - eh;
dxdt_KIDNEY = f_kidney - er;
dxdt_REST = f_rest;
dxdt_DEPOT = Kdiss>0 ? -dissolution : (Kgas>0 ? -gastric : -uptake);
dxdt_DISS = Kdiss>0 ? dissolution-gastric : 0;
dxdt_MET = Fmet*MRatio*eh - CLmet*MET/Vmet;
dxdt_MET_OUT = CLmet*MET/Vmet;
dxdt_AUC_METABOLITE = MET/Vmet;
dxdt_MET3 = Fmet3*MRatio3*eh - CLmet3*MET3/Vmet3;
dxdt_MET_OUT3 = CLmet3*MET3/Vmet3;
dxdt_AUC_METABOLITE3 = MET3/Vmet3;
dxdt_MET2 = Fmet2*MRatio2*eh - CLmet2*MET2/Vmet2;
dxdt_MET_OUT2 = CLmet2*MET2/Vmet2;
dxdt_AUC_METABOLITE2 = MET2/Vmet2;
dxdt_GI1 = gastric - (ka+Ktrans)*GI1;
dxdt_GI2 = Ktrans*GI1 - (ka+Ktrans)*GI2;
dxdt_GI3 = Ktrans*GI2 - (ka+Ktrans)*GI3;
dxdt_ELIM_H = eh;
dxdt_ELIM_R = er;
dxdt_LOSS = uptake*(1-fa*fg) + Ktrans*GI3;
dxdt_AUC_PLASMA = BLOOD/V_blood/BP;
dxdt_AUC_LIVER = LIVER/V_liver;
dxdt_AUC_KIDNEY = KIDNEY/V_kidney;
dxdt_AUC_REST = REST/V_rest;
$TABLE
double C_plasma = BLOOD/V_blood/BP;
double C_liver = LIVER/V_liver;
double C_kidney = KIDNEY/V_kidney;
double C_rest = REST/V_rest;
double C_metabolite = MET/Vmet;
double C_metabolite3 = MET3/Vmet3;
double C_metabolite2 = MET2/Vmet2;
double Mass = BLOOD + LIVER + KIDNEY + REST + DEPOT + DISS + GI1 + GI2 + GI3 + ELIM_H + ELIM_R + LOSS;
$CAPTURE
C_metabolite C_metabolite3 C_metabolite2 C_plasma C_liver C_kidney C_rest Mass
