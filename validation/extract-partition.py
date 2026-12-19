"""Run from package root with PKSimDB.sqlite path as argument. See inst/physiology."""
import csv
import sqlite3
import sys

db = sqlite3.connect("file:" + sys.argv[1] + "?mode=ro", uri=True)
columns = ['Vf (water)-PT', 'Vf (neutral lipid)-PT', 'Vf (phospholipid)-PT',
           'Albumin ratio (tissue/plasma)-PT', 'Vf (intracellular water)-RR',
           'Vf (extracellular water)-RR', 'Vf (neutral lipid)-RR',
           'Vf (neutral phospholipid)-RR', 'Acidic phospholipids [mg/g] - RR',
           'Albumin ratio (tissue/plasma)', 'Lipoprotein ratio (tissue/plasma)']
with open('inst/physiology/partition.csv','w') as f:
    w = csv.writer(f, lineterminator='\n')
    w.writerow('organ water_pt lipid_pt pl_pt albumin_pt iw ew lipid pl ap albumin lipoprotein'.split())
    for organ in 'Liver Kidney Muscle Fat Brain SmallIntestine Lung Bone Heart Skin Spleen'.split():
        d = dict(db.execute("""select parameter_name,default_value from tab_container_parameter_values
            where species='Human' and container_name=? and parameter_value_version='TissueComposition_PKSim'""",(organ,)))
        if organ in ('Fat','Muscle'):
            d.update(db.execute("""select parameter_name,mean_value from tab_container_parameter_curves
                where species='Human' and container_name=? and population='European_ICRP_2002'
                and gender='MALE' and age<=30 order by age""",(organ,)))
        w.writerow([organ]+[d[k] for k in columns])
