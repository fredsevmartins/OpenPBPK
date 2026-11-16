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
CLrenal = 0,
GFR = 7.499720981237627,
ka = 1,
fa = 1,
fg = 1,
K_liver = 2,
K_kidney = 2,
K_rest = 1
$CMT
BLOOD LIVER KIDNEY REST DEPOT ELIM_H ELIM_R LOSS AUC_PLASMA AUC_LIVER AUC_KIDNEY AUC_REST
$ODE
double c_blood = BLOOD/V_blood;
double c_liver = LIVER/V_liver;
double c_kidney = KIDNEY/V_kidney;
double c_rest = REST/V_rest;
double b_liver = c_liver * BP/K_liver;
double b_kidney = c_kidney * BP/K_kidney;
double b_rest = c_rest * BP/K_rest;
double eh = fu * CLint * c_liver/K_liver;
double er = (fu * GFR + CLrenal) * c_kidney/K_kidney;
double absorb = ka*DEPOT*fa*fg;
double f_liver = Q_liver * (c_blood - b_liver);
double f_kidney = Q_kidney * (c_blood - b_kidney);
double f_rest = Q_rest * (c_blood - b_rest);
dxdt_BLOOD = -f_liver-f_kidney-f_rest;
dxdt_LIVER = f_liver + absorb - eh;
dxdt_KIDNEY = f_kidney - er;
dxdt_REST = f_rest;
dxdt_DEPOT = -ka*DEPOT;
dxdt_ELIM_H = eh;
dxdt_ELIM_R = er;
dxdt_LOSS = ka*DEPOT*(1-fa*fg);
dxdt_AUC_PLASMA = BLOOD/V_blood/BP;
dxdt_AUC_LIVER = LIVER/V_liver;
dxdt_AUC_KIDNEY = KIDNEY/V_kidney;
dxdt_AUC_REST = REST/V_rest;
$TABLE
double C_plasma = BLOOD/V_blood/BP;
double C_liver = LIVER/V_liver;
double C_kidney = KIDNEY/V_kidney;
double C_rest = REST/V_rest;
double Mass = BLOOD + LIVER + KIDNEY + REST + DEPOT + ELIM_H + ELIM_R + LOSS;
$CAPTURE
C_plasma C_liver C_kidney C_rest Mass
