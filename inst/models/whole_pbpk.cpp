$PROB
OpenPBPK whole amount-based PBPK. Units mg, L, h. See docs/equations.md.
$PARAM
V_art = 1.3393749999999998,
V_ven = 4.0181249999999995,
V_lung = 0.50645,
V_liver = 1.7135999999999998,
V_kidney = 0.2933,
V_muscle = 26.894,
V_adipose = 14.602,
V_brain = 1.3517000000000001,
V_gut = 1.106,
V_rest = 11.5262,
Q_CO = 335.9991161778097,
Q_hepatic_artery = 18.005138464152296,
Q_kidney = 74.40187862122285,
Q_muscle = 44.99832588742576,
Q_adipose = 15.594773153628678,
Q_brain = 42.00714965870369,
Q_gut = 69.00033708197716,
Q_rest = 71.99151331069925,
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
K_lung = 1,
K_liver = 2,
K_kidney = 2,
K_muscle = 1,
K_adipose = 5,
K_brain = 1,
K_gut = 1,
K_rest = 1
$CMT
ART VEN LUNG LIVER KIDNEY MUSCLE ADIPOSE BRAIN GUT REST DEPOT DISS MET MET_OUT AUC_METABOLITE MET3 MET_OUT3 AUC_METABOLITE3 MET2 MET_OUT2 AUC_METABOLITE2 GI1 GI2 GI3 ELIM_H ELIM_R LOSS AUC_PLASMA AUC_LUNG AUC_LIVER AUC_KIDNEY AUC_MUSCLE AUC_ADIPOSE AUC_BRAIN AUC_GUT AUC_REST
$ODE
double c_art = ART/V_art;
double c_ven = VEN/V_ven;
double c_lung = LUNG/V_lung;
double c_liver = LIVER/V_liver;
double c_kidney = KIDNEY/V_kidney;
double c_muscle = MUSCLE/V_muscle;
double c_adipose = ADIPOSE/V_adipose;
double c_brain = BRAIN/V_brain;
double c_gut = GUT/V_gut;
double c_rest = REST/V_rest;
double b_lung = c_lung * BP/K_lung;
double b_liver = c_liver * BP/K_liver;
double b_kidney = c_kidney * BP/K_kidney;
double b_muscle = c_muscle * BP/K_muscle;
double b_adipose = c_adipose * BP/K_adipose;
double b_brain = c_brain * BP/K_brain;
double b_gut = c_gut * BP/K_gut;
double b_rest = c_rest * BP/K_rest;
double cuh = fu*c_liver/K_liver;
double eh = CLint*cuh + Vmax*cuh/(Km + fmax(0.0,cuh));
double er = (fu*(GFR+CLsec)*(1-Freabs) + CLrenal)*c_kidney/K_kidney;
double dissolution = Kdiss*fmin(fmax(0.0,DEPOT),fmax(0.0,Dcap-DISS));
double gastric = Kgas*(Kdiss>0 ? DISS : DEPOT);
double uptake = ka*(Kgas>0 ? GI1+GI2+GI3 : DEPOT);
double absorb = uptake*fa*fg;
dxdt_VEN = Q_hepatic_artery*b_liver + Q_gut*b_liver + Q_kidney*b_kidney + Q_muscle*b_muscle + Q_adipose*b_adipose + Q_brain*b_brain + Q_rest*b_rest - Q_CO*c_ven;
dxdt_LUNG = Q_CO*(c_ven-b_lung);
dxdt_ART = Q_CO*(b_lung-c_art);
dxdt_LIVER = Q_hepatic_artery*c_art + Q_gut*b_gut - (Q_hepatic_artery+Q_gut)*b_liver + absorb - eh;
dxdt_KIDNEY = Q_kidney*(c_art-b_kidney) - er;
dxdt_MUSCLE = Q_muscle*(c_art-b_muscle);
dxdt_ADIPOSE = Q_adipose*(c_art-b_adipose);
dxdt_BRAIN = Q_brain*(c_art-b_brain);
dxdt_GUT = Q_gut*(c_art-b_gut);
dxdt_REST = Q_rest*(c_art-b_rest);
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
dxdt_AUC_PLASMA = VEN/V_ven/BP;
dxdt_AUC_LUNG = LUNG/V_lung;
dxdt_AUC_LIVER = LIVER/V_liver;
dxdt_AUC_KIDNEY = KIDNEY/V_kidney;
dxdt_AUC_MUSCLE = MUSCLE/V_muscle;
dxdt_AUC_ADIPOSE = ADIPOSE/V_adipose;
dxdt_AUC_BRAIN = BRAIN/V_brain;
dxdt_AUC_GUT = GUT/V_gut;
dxdt_AUC_REST = REST/V_rest;
$TABLE
double C_plasma = VEN/V_ven/BP;
double C_lung = LUNG/V_lung;
double C_liver = LIVER/V_liver;
double C_kidney = KIDNEY/V_kidney;
double C_muscle = MUSCLE/V_muscle;
double C_adipose = ADIPOSE/V_adipose;
double C_brain = BRAIN/V_brain;
double C_gut = GUT/V_gut;
double C_rest = REST/V_rest;
double C_metabolite = MET/Vmet;
double C_metabolite3 = MET3/Vmet3;
double C_metabolite2 = MET2/Vmet2;
double Mass = ART + VEN + LUNG + LIVER + KIDNEY + MUSCLE + ADIPOSE + BRAIN + GUT + REST + DEPOT + DISS + GI1 + GI2 + GI3 + ELIM_H + ELIM_R + LOSS;
$CAPTURE
C_metabolite C_metabolite3 C_metabolite2 C_plasma C_lung C_liver C_kidney C_muscle C_adipose C_brain C_gut C_rest Mass
