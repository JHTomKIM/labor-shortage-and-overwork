* Estimation Results (Stage 2)

eststo clear

* Relationship between Weekly Working Hours and Job Satisfaction (Equation 4.4 and 4.5) (Table 11)

feologit js_composite worktime c.worktime#c.worktime i.worktime_40#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit500

feologit js_composite worktime i.worktime_40#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit6

feologit js_composite worktime c.worktime#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit11

feologit js_composite worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit12

esttab feologit12 feologit11 feologit6 feologit500 using "comparison.csv", replace se scalars(N_true N_group r2_p ll) order(1.worktime_40#c.worktime worktime c.worktime#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) unstack b(%5.4f) se(%5.4f) nomtitle label

* Decomposition of Working Hours into Daily Hours and Workdays (Equation 4.4a) (Table A4)

feologit js_composite c.workhour c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit13

feologit js_composite c.workhour#c.workhour workhour c.workday#c.workday workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit14

feologit js_composite workhour c.workday#c.workday workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit15

feologit js_composite workhour c.workhour#c.workhour workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit16

esttab feologit13 feologit14 feologit16 feologit15 using "detailed_comparison.csv", se scalars(N_true N_group r2_p ll) order(workhour c.workhour#c.workhour workday c.workday#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) unstack b(%5.4f) se(%5.4f) label nomtitle replace

* Decomposition of Working Hours into Daily Hours and Workdays (Equation 4.5a) (Table A5)

feologit js_composite c.workhour c.workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry, group(pid) vce(cl pid) threshold

eststo feologit7

feologit js_composite c.workhour#c.workhour workhour c.workday#c.workday workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit8

feologit js_composite workhour c.workday#c.workday workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit9

feologit js_composite workhour c.workhour#c.workhour workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit10

esttab feologit7 feologit8 feologit10 feologit9 using "detailed_dummy_comparison_1.csv", se scalars(N_true N_group r2_p ll) order(1.worktime_40#c.workhour 1.worktime_40#c.workday workhour c.workhour#c.workhour workday c.workday#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) unstack label nomtitle replace

* Reduced-form diagnostic only. This does not establish the exclusion restriction.
* Preliminary Test on Exclusion Restriction (Equation 4.6) (Table 12)

feologit js_composite i.cluster#c.labor_shortage_rate, group(pid) vce(cl pid) threshold

eststo feologit_er1

feologit js_composite i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, group(pid) vce(cl pid) threshold

eststo feologit_er2

feologit js_composite i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job, group(pid) vce(cl pid) threshold

eststo feologit_er3

feologit js_composite i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize, group(pid) vce(cl pid) threshold

eststo feologit_er4

feologit js_composite i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.address, group(pid) vce(cl pid) threshold

eststo feologit_er5

esttab feologit_er1 feologit_er2 feologit_er3 feologit_er4 feologit_er5 using "lbsresultcluster.csv", se scalars(N_true N_group r2_p ll) order(*.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) unstack label nomtitle replace b(%5.4f) se(%5.4f)
