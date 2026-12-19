* Cohort membership, when the origin flags are available.
foreach cohort in sample09 sample18 {
    capture confirm numeric variable `cohort', exact
    if !_rc {
        table year `cohort'
        collect export "`cohort'_year.tex", replace
    }
}
eststo clear
* Summary Statistics of Demographic Characteristics (Table 3)

estpost tabstat age female edu_scale number_household spouse_exist nonlaborinc_mon, by(worktime_40) statistics(mean sd) column(statistics) listwise

esttab . using "summary_demo.csv", main(mean) aux(sd) unstack nonumber brackets label replace

eststo clear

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

esttab . using "summary_work.csv", main(mean) aux(sd) unstack nonumber brackets label replace

eststo clear

* T-Test Summary Table (2025.07.21)

** Labor characteristics

foreach labor in js_composite worktime workday workhour wage_h wage_mon paid_vac pub_soc foe11 foe13 tenured_years labor_shortage_rate {

    estpost ttest `labor', by(worktime_40) unequal
    eststo `labor'

}

esttab using "ttest_labor.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

* Descriptive Statistics of Working Schedules (Table 5)

table workday worktime_40, statistic(mean workhour) statistic(sd workhour) statistic(count workhour) nformat(%9.4f)
collect export "summary_schedule.xlsx", replace

* T-Test Summary Table (2025.07.21)

** Daily working hours per weekly working days

eststo clear

forvalues d = 3/7 {

    estpost ttest workhour if workday == `d', by(worktime_40) unequal
    eststo workhour`d'

}

ttest workhour, by(worktime_40) unequal

esttab using "ttest_workhour.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace

* Table 6. Retain the original regional grouping only when supplied.
foreach field in job fsize region {
    capture confirm numeric variable `field', exact
    if _rc {
        display as text "Skipping `field'. No original region grouping supplied."
        continue
    }
    estpost tabulate `field' worktime_40
    esttab . using "summary_`field'.csv", main(b) aux(colpct) unstack nonumber brackets label replace noobs nomtitle nonotes
}
* Table A3. Keep the thesis item set explicit.
eststo clear
estpost tabstat js_composite js_reward js_value js_workenvironment js_community js_worktime, by(worktime_40) statistics(mean sd) column(statistics) listwise
esttab . using "summary_js.csv", main(mean) aux(sd) unstack nonumber brackets label replace
eststo clear

foreach job in js_composite js_reward js_value js_workenvironment js_community js_worktime {

    estpost ttest `job', by(worktime_40) unequal
    eststo `job'

}

esttab using "ttest_job.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace



* Overtime Worker and Working Hour Distribution by Cluster (Table 7)

bysort cluster: tabstat worktime, by(worktime_40) statistics(mean sd) column(statistics)
table cluster worktime_40, statistic(mean worktime) statistic(sd worktime) statistic(count worktime)
collect export "summary_cluster.xlsx", replace

eststo clear

forvalues c = 1/4 {

    estpost ttest worktime if cluster == `c', by(worktime_40) unequal
    eststo worktime`c'

}

esttab using "ttest_cluster.csv", cells("b(fmt(3)) se(fmt(3) par) p(fmt(3))") label star(* 0.05 ** 0.01 *** 0.001) noobs nonum long unstack replace
