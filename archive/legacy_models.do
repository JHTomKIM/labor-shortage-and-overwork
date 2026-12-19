* Original thesis models. Reference only. Requires legacy data and variables.
exit 0

* ANALYSIS *

//////////////////////////////////////////////

* Order clusters by shortage rate using the earlier R classification.

/*

recode cluster (1=3) (2=1) (3=4) (4=2), gen(cluster_ord)

drop cluster

rename cluster_ord cluster

lab var cluster "Clustered Classification of industries based on LSR"

save "final_data_lsr.dta", replace

* Classify the 1998, 2009 and 2018 samples.

merge 1:1 pid year using "sample_origin.dta"

keep if _merge == 3

save "final_data_lsr.dta", replace

eststo clear

table year sample09

collect export "sample09_year.tex", replace

eststo clear

table year sample18

collect export "sample18_year.tex", replace

*/

* Integrated samples include continuing households and refreshment cohorts.
* Sample membership and first observation need not coincide.
// (sample98=1 or sample98=2) and sample18=3

* Aggregated Job Satisfaction by Weekly Working Hours (Figure 4)

twoway (fpfitci js_composite worktime, xtitle(Total Working Hours per a Week) ytitle(Level of Job Satisfaction) legend(pos(12) row(1)) xline(40) estopts(vce(cl pid)))

eststo clear

* Summary Statistics of Demographic Characteristics (Table 3)

estpost tabstat age female edu_scale number_household spouse_exist nonlaborinc_mon, by(worktime_40) statistics(mean sd) column(statistics) listwise

esttab using "summary_demo.csv", main(mean) aux(sd) unstack nonumber brackets label replace

eststo clear

* Comparison of Average Working Hours by Demographic Characteristics (+ Revision)

** Generate bin for Age, Household Size, Non-Labor Income and Year of Education

egen age_bin = cut(age), at(18, 30, 40, 50, 60, 66)

* Group households with six to ten members.

egen hsize_bin = cut(number_household), at(1,2,3,4,5,6,11)

* Group nonlabor income for descriptive comparisons.
* 0 = 0 income
* 1 = Low income (bottom 50% of positive values)
* 2 = High income (top 50% of positive values)

egen nonlaborinc_bin = cut(nonlaborinc_mon), at(0,1,36,4575)

drop _merge

save "final_data_lsr.dta", replace

* Education and completion status

use Sample.dta, clear

keep pid year p_0110 p_0111

recode p_0110(1/4=1)(5=2)(6=3)(7=4)(8/9=5), gen(edu)
mvdecode edu, mv(-1)

recode p_0111(1=1)(2/5=2), gen(degree)
mvdecode degree, mv(-1)
replace edu =1 if edu==2 & degree!=1
replace edu =2 if edu==3 & degree!=1
replace edu =3 if edu==4 & degree!=1
replace edu =4 if edu==5 & degree!=1

tab edu, gen(edu_dum_)

lab var edu "Education group based on highest completed level"
lab var degree "Graduation status (1 = graduated, 2 = other)"

tab edu
tab degree

merge 1:1 pid year using "final_data_lsr"

keep if _merge != 1

foreach household in age female edu_scale number_household spouse_exist nonlaborinc_mon {

    estpost ttest `household', by(worktime_40) unequal
    eststo `household'

}

* T-Test Summary Table (2025.07.21)

** Household

foreach household in age female edu_scale number_household spouse_exist nonlaborinc_mon {

    estpost ttest `household', by(worktime_40) unequal
    eststo `household'

}

esttab using "ttest_household.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

* Summary Statistics of Labor Characteristics (Table 4)

eststo clear

estpost tabstat js_composite worktime workday workhour wage_h wage_mon paid_vac pub_soc foe11 foe13 tenured_years, by(worktime_40) statistics(mean sd) column(statistics) listwise

esttab using "summary_work.csv", main(mean) aux(sd) unstack nonumber brackets label replace

eststo clear

* T-Test Summary Table (2025.07.21)

** Labor characteristics

foreach labor in js_composite worktime workday workhour wage_h wage_mon paid_vac pub_soc foe11 foe13 tenured_years labor_shortage_rate {

    estpost ttest `labor', by(worktime_40) unequal
    eststo `labor'

}

esttab using "ttest_labor.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

* Descriptive Statistics of Working Schedules (Table 5)

table workday worktime_40, stat(sd workhour) nformat(%5.4f)

* T-Test Summary Table (2025.07.21)

** Daily working hours per weekly working days

eststo clear

forvalues d = 3/7 {

    estpost ttest workhour if workday == `d', by(worktime_40) unequal
    eststo workhour`d'

}

ttest workhour, by(worktime_40) unequal

esttab using "ttest_workhour.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

* Descriptive Statistics of Working Environment (Table 6)

eststo clear

estpost tab job worktime_40

esttab using "summary_descr.csv", main(b) aux(colpct) unstack nonumber brackets label replace noobs nomtitle nonotes

estpost tab fsize worktime_40

esttab using "summary_descr.csv", main(b) aux(colpct) unstack nonumber brackets label append noobs nonotes

estpost tab region worktime_40

esttab using "summary_region.csv", main(b) aux(colpct) unstack nonumber brackets label append noobs nonotes

* Summary Statistics on Each Domain of Job Satisfaction (Table A3)

eststo clear

table cluster worktime, by(worktime_40) statistics(mean sd) column(statistics) listwise

esttab using "summary_js.csv", main(mean) aux(sd) unstack nonumber brackets label replace

eststo clear

foreach job in js_composite js_reward js_value js_workenvironment js_community js_worktime {

    estpost ttest `job', by(worktime_40) unequal
    eststo `job'

}

esttab using "ttest_job.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

xtset pid year, yearly

* Overtime Worker and Working Hour Distribution by Cluster (Table 7)

bysort cluster: tabstat worktime, by(worktime_40) statistics(mean sd) column(statistics)
tab cluster worktime_40

eststo clear

forvalues c = 1/4 {

    estpost ttest worktime if cluster == `c', by(worktime_40) unequal
    eststo worktime`c'

}

esttab using "ttest_cluster.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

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

esttab reghdfe1 reghdfe2 reghdfe3 reghdfe4 using "stage1_comparison.csv", replace se scalars(N_group r2 F) unstack b(%5.4f) se(%5.4f) nomtitle label

* Effects of Labor Shortage Cluster Group on Working Hour Decisions (Equation 4.2) (Table 9)

reghdfe worktime i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel1

reghdfe workhour i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel2

reghdfe workday i.cluster wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel3

* Overtime logit: check observation loss from perfect prediction.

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

* Overtime logit: check observation loss from perfect prediction.

reghdfe worktime_40 i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

eststo cmodel4_int

esttab cmodel1_int cmodel2_int cmodel3_int cmodel4_int using "stage1_cluster_int.csv", replace se scalars(N_group r2 F) unstack b(%5.4f) se(%5.4f) nomtitle label

* Estimation Results (Stage 2)

eststo clear

* Relationship between Weekly Working Hours and Job Satisfaction (Equation 4.4 and 4.5) (Table 11)

* Job satisfaction and weekly working hours.

feologit js_composite worktime c.worktime#c.worktime i.worktime_40#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit500

* Job satisfaction and weekly working hours.

feologit js_composite worktime i.worktime_40#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit6

* Job satisfaction and weekly working hours.

feologit js_composite worktime c.worktime#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit11

* Job satisfaction and weekly working hours.

feologit js_composite worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit12

esttab feologit12 feologit11 feologit6 feologit500 using "comparison.csv", replace se scalars(N_true N_group r2_p ll) order(1.worktime_40#c.worktime worktime c.worktime#c.worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) drop(0.worktime_40#c.worktime *.fsize *.job *.industry *.address cut1 cut2 cut3 cut4 cut5 cut6 cut7 cut8 cut9 cut10 cut11 cut12 cut13 cut14 cut15 cut16 cut17 cut18 cut19 cut20) unstack b(%5.4f) se(%5.4f) nomtitle label

* Decomposition of Working Hours into Daily Hours and Workdays (Equation 4.4a) (Table A4)

* Job satisfaction and weekly working hours.

feologit js_composite c.workhour c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit13

* Job satisfaction and weekly working hours.

feologit js_composite c.workhour#c.workhour workhour c.workday#c.workday workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit14

* Job satisfaction and daily hours and days worked.

feologit js_composite workhour c.workday#c.workday workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit15

* Job satisfaction and daily hours and days worked.

feologit js_composite workhour c.workhour#c.workhour workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit16

esttab feologit13 feologit14 feologit16 feologit15 using "detailed_comparison.csv", se scalars(N_true N_group r2_p ll) order(workhour c.workhour#c.workhour workday c.workday#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) drop( *.fsize *.job *.industry *.address cut1 cut2 cut3 cut4 cut5 cut6 cut7 cut8 cut9 cut10 cut11 cut12 cut13 cut14 cut15 cut16 cut17 cut18 cut19 cut20) unstack b(%5.4f) se(%5.4f) label nomtitle replace

* Decomposition of Working Hours into Daily Hours and Workdays (Equation 4.5a) (Table A5)

* Job satisfaction and weekly working hours.

feologit js_composite c.workhour c.workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry, group(pid) vce(cl pid) threshold

eststo feologit7

* Job satisfaction and weekly working hours.

feologit js_composite c.workhour#c.workhour workhour c.workday#c.workday workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit8

* Job satisfaction and daily hours and days worked.

feologit js_composite workhour c.workday#c.workday workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit9

* Job satisfaction and daily hours and days worked.

feologit js_composite workhour c.workhour#c.workhour workday i.worktime_40#c.workhour i.worktime_40#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.fsize i.industry i.address, group(pid) vce(cl pid) threshold

eststo feologit10

esttab feologit7 feologit8 feologit10 feologit9 using "detailed_dummy_comparison_1.csv", se scalars(N_true N_group r2_p ll) order(1.worktime_40#c.workhour 1.worktime_40#c.workday workhour c.workhour#c.workhour workday c.workday#c.workday wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) drop(0.worktime_40#c.workday 0.worktime_40#c.workhour *.fsize *.job *.industry *.address cut1 cut2 cut3 cut4 cut5 cut6 cut7 cut8 cut9 cut10 cut11 cut12 cut13 cut14 cut15 cut16 cut17 cut18 cut19 cut20) unstack label nomtitle replace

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

esttab feologit_er1 feologit_er2 feologit_er3 feologit_er4 feologit_er5 using "lbsresultcluster.csv", se scalars(N_true N_group r2_p ll) order(*.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) drop(*.address *.fsize *.job cut1 cut2 cut3 cut4 cut5 cut6 cut7 cut8 cut9 cut10 cut11 cut12 cut13 cut14 cut15 cut16 cut17 cut18 cut19 cut20) unstack label nomtitle replace b(%5.4f) se(%5.4f)

* Two-stage predictor substitution

foreach dependent in worktime worktime_sq {

    reghdfe `dependent' i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

    predict double xb_`dependent', xb

    gen xb_`dependent'_clean = xb_`dependent' if e(sample)

    drop xb_`dependent'

    rename xb_`dependent'_clean xb_`dependent'
}

* Diagnostic: fitted values from OLS

foreach h_vector in worktime worktime_sq {

    reg `h_vector' xb_`h_vector', cluster(pid)

}

* Diagnostic: first-stage comparisons

foreach h_vector in worktime worktime_sq {

    ttest `h_vector' = xb_`h_vector'

}

gen worktime_40_xb = (xb_worktime > 40) if xb_worktime ~=.

* Average causal response: compare empirical CDFs.

save "final_data_lsr.dta", replace

* Store low-instrument CDFs.
forvalues c = 1/4 {
    use "final_data_lsr.dta", clear
    keep if cluster == `c'
    gen bin = round(xb_worktime, 0.1)
    xtile lsr_q = labor_shortage_rate, nq(4)
    gen low_IV = lsr_q == 1
    keep if low_IV == 1
    gen one = 1
    collapse (sum) N=one, by(bin)
    gen cum_low = sum(N)
    gen total_low = cum_low[_N]
    gen cdf_low = cum_low / total_low
    tempfile low`c'
    save `low`c'', replace
}

* Store high-instrument CDFs.
forvalues c = 1/4 {
    use "final_data_lsr.dta", clear
    keep if cluster == `c'
    gen bin = round(xb_worktime, 0.1)
    xtile lsr_q = labor_shortage_rate, nq(4)
    gen high_IV = lsr_q == 4
    keep if high_IV == 1
    gen one = 1
    collapse (sum) N=one, by(bin)
    gen cum_high = sum(N)
    gen total_high = cum_high[_N]
    gen cdf_high = cum_high / total_high
    tempfile high`c'
    save `high`c'', replace
}

* Merge by bin and compute CDF differences.
forvalues c = 1/4 {
    use `low`c'', clear
    merge 1:1 bin using `high`c'', nogenerate
    gen gap = cdf_low - cdf_high
    gen cluster = `c'
    tempfile temp`c'
    save `temp`c'', replace

}

use `temp1', clear
foreach c in 2 3 4 {
    append using `temp`c''
}

* Normalize differences to construct weights.
gen weight = .
levelsof cluster, local(clus)
foreach c of local clus {
    gen gap_`c' = gap if cluster == `c'
    egen total_`c' = total(gap_`c')
    replace weight = gap / total_`c' if cluster == `c'
    drop gap_`c' total_`c'
}

twoway ///
    (line gap bin if cluster==1 & bin > 25, lcolor(blue) lpattern(dot)) ///
    (line gap bin if cluster==2 & bin > 25, lcolor(green) lpattern(dash)) ///
    (line gap bin if cluster==3 & bin > 25, lcolor(orange) lpattern(dash)) ///
    (line gap bin if cluster==4 & bin > 25, lcolor(red) lpattern(dash)), ///
    xlabel(25(5)55, labsize(small)) ///
    xscale(range(25 55)) ///
    ytitle("CDF(Low LSR) − CDF(High LSR)", size(small)) ///
    xtitle("Fitted Working Hours (Rounded at 0.5 hours)", size(small)) ///
    legend(order(1 "Cluster 1 (Placebo)" 2 "Cluster 2" 3 "Cluster 3" 4 "Cluster 4") ///
           row(1) position(12) size(small) region(lstyle(none)))

twoway ///
    (line weight bin if cluster==1 & bin > 25, lcolor(blue) lpattern(dot)) ///
    (line weight bin if cluster==2 & bin > 25, lcolor(green) lpattern(dash)) ///
    (line weight bin if cluster==3 & bin > 25, lcolor(orange) lpattern(dash)) ///
    (line weight bin if cluster==4 & bin > 25, lcolor(red) lpattern(dash)), ///
    xlabel(25(5)55, labsize(small)) ///
    xscale(range(25 55)) ///
    ytitle("CDF(Low LSR) − CDF(High LSR)", size(small)) ///
    xtitle("Fitted Working Hours (Rounded at 0.5 hours)", size(small)) ///
    legend(order(1 "Cluster 1 (Placebo)" 2 "Cluster 2" 3 "Cluster 3" 4 "Cluster 4") ///
           row(1) position(12) size(small) region(lstyle(none)))

save "acr.dta", replace

* Within-cluster comparisons

forvalues c = 1/4 {
    use "final_data_lsr.dta", clear
    keep if cluster == `c'
    gen bin = round(xb_worktime, 0.1)
    gen one = 1
    collapse (sum) N=one, by(bin)
    gen cum = sum(N)
    gen total = cum[_N]
    gen cdf = cum / total
    tempfile clus`c'
    save `clus`c'', replace
}

* Use cluster 1 as the reference.
use `clus1', clear
rename cdf cdf1

forvalues c = 2/4 {
    merge 1:1 bin using `clus`c'', nogenerate
    rename cdf cdf`c'
}

gen gap_2 = cdf1 - cdf2
gen gap_3 = cdf1 - cdf3
gen gap_4 = cdf1 - cdf4

twoway ///
    (line gap_2 bin if bin > 25, lcolor(green) lpattern(dash)) ///
    (line gap_3 bin if bin > 25, lcolor(orange) lpattern(dot)) ///
    (line gap_4 bin if bin > 25, lcolor(red) lpattern(longdash)), ///
    xlabel(25(5)55, labsize(small)) ///
    xscale(range(25 55)) ///
    ytitle("CDF(Cluster 1) − CDF(Cluster c)", size(small)) ///
    xtitle("Fitted Working Hours (Rounded)", size(small)) ///
    legend(order(1 "Gap: C1 − C2" 2 "Gap: C1 − C3" 3 "Gap: C1 − C4") ///
           row(1) position(12) size(small) region(lstyle(none))) ///
    title("Relative ACR Weights: Cluster 1 vs Others")

save "acr_intra.dta", replace

use "final_data_lsr.dta", clear

* 2SPS-IV Estimates of Overtime Effects on Job Satisfaction (Equation 4.7 and 4.8) (Table 13)

**Equation 4.7

feologit js_composite xb_worktime xb_worktime_sq wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.industry i.fsize i.address, threshold group(pid) vce(cl pid)

eststo feologit_iv1_simple

**Equation 4.8

feologit js_composite xb_worktime xb_worktime_sq i.worktime_40_xb#c.xb_worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.industry i.fsize i.address, group(pid) vce(cl pid) threshold

eststo feologit_iv2_simple

esttab feologit_iv1_simple feologit_iv2_simple using "simple2SPS.csv", se scalars(N_true N_group r2_p ll) order(xb_worktime xb_worktime_sq 1.worktime_40_xb#c.xb_worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) drop(0.worktime_40_xb#c.xb_worktime *.address *.fsize *.job cut1 cut2 cut3 cut4 cut5 cut6 cut7 cut8 cut9 cut10 cut11 cut12 cut13 cut14 cut15 cut16 cut17 cut18 cut19 cut20) unstack label nomtitle replace b(%5.4f) se(%5.4f)

save "final_data_lsr.dta", replace
