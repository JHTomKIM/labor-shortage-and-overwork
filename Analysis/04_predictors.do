* Fit hours and squared hours separately. Preserve the original xb convention.
args mode
eststo clear
foreach v in xb_worktime xb_worktime_sq worktime_40_xb {
    capture confirm variable `v', exact
    if !_rc drop `v'
}
capture confirm variable worktime_sq, exact
if _rc {
    generate double worktime_sq = worktime^2
}
* Two-stage predictor substitution

foreach dependent in worktime worktime_sq {

    reghdfe `dependent' i.cluster#c.labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years, absorb(i.pid i.job i.fsize i.address) vce(cl pid)

    eststo first_`dependent'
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

esttab first_worktime first_worktime_sq using "predictors.csv", se replace
if "`mode'" != "figures" {
    * 2SPS-IV Estimates of Overtime Effects on Job Satisfaction (Equation 4.7 and 4.8) (Table 13)

    **Equation 4.7

    feologit js_composite xb_worktime xb_worktime_sq wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.industry i.fsize i.address, threshold group(pid) vce(cl pid)

    eststo feologit_iv1_simple

    **Equation 4.8

    feologit js_composite xb_worktime xb_worktime_sq i.worktime_40_xb#c.xb_worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years i.job i.industry i.fsize i.address, group(pid) vce(cl pid) threshold

    eststo feologit_iv2_simple

    esttab feologit_iv1_simple feologit_iv2_simple using "simple2SPS.csv", se scalars(N_true N_group r2_p ll) order(xb_worktime xb_worktime_sq 1.worktime_40_xb#c.xb_worktime wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years) unstack label nomtitle replace b(%5.4f) se(%5.4f)

}
