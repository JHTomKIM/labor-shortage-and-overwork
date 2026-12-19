* Tables 8-10. The FE logit is a separate robustness regression.
eststo clear
* Effects of Industrial Labor Shortage on Working Hour Decisions (Equation 4.1) (Table 8)

reghdfe worktime labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.industry i.fsize i.address) vce(cl pid)

eststo reghdfe1

reghdfe workhour labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.industry i.fsize i.address) vce(cl pid)

eststo reghdfe2

reghdfe workday labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.industry i.fsize i.address) vce(cl pid)

eststo reghdfe3

reghdfe worktime_40 labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.industry i.fsize i.address) vce(cl pid)

eststo reghdfe4

* Overtime logit: check observation loss from perfect prediction.

xtlogit worktime_40 labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.industry i.fsize i.address, fe
eststo overtime_logit
esttab overtime_logit using "overtime_logit.csv", se replace

esttab reghdfe1 reghdfe2 reghdfe3 reghdfe4 using "stage1_comparison.csv", replace se scalars(N_group r2 F) unstack b(%5.4f) se(%5.4f) nomtitle label

* Effects of Labor Shortage Cluster Group on Working Hour Decisions (Equation 4.2) (Table 9)

reghdfe worktime i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel1

reghdfe workhour i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel2

reghdfe workday i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel3

reghdfe worktime_40 i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel4

esttab cmodel1 cmodel2 cmodel3 cmodel4 using "stage1_cluster.csv", replace se scalars(N_group r2 F) unstack b(%5.4f) se(%5.4f) nomtitle label

* Effects of Labor Shortage Cluster Group on Working Hour Decisions (Equation 4.3) (Table 10)

reghdfe worktime i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel1_int

reghdfe workhour i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel2_int

reghdfe workday i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel3_int

reghdfe worktime_40 i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel4_int

esttab cmodel1_int cmodel2_int cmodel3_int cmodel4_int using "stage1_cluster_int.csv", replace se scalars(N_group r2 F) unstack b(%5.4f) se(%5.4f) nomtitle label
