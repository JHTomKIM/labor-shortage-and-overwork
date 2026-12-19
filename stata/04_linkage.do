* Match workers to shortage rates and audit sample retention

* Link two specifications to workers: national division by size and regional section by size.

use "rev_cleaned_sample", clear

foreach period in 2009_2017 2018_2023 {

    merge m:1 year fsize indcode_mid using "national_mid_`period'_annual_long.dta", ///
        keepusing(lsr) update keep(1 3 4 5) nogen

}

rename lsr lsr_mid

lab var lsr_mid "Industrial Labor Shortage (Subcategory)"

foreach period in 2009_2017 2018_2023 {

    merge m:1 year fsize address indcode_large using "regional_size_`period'_annual_long.dta", ///
        keepusing(lsr) update keep(1 3 4 5) nogen

}

rename lsr lsr_regional

lab var lsr_regional "Industrial Labor Shortage (Regional)"

* Inspect linkage before enforcing complete cases. Do not impute missing regions.
count if jobtype == 1 & inrange(fsize, 2, 6) & !missing(indcode_large)
count if jobtype == 1 & inrange(fsize, 2, 6) & !missing(indcode_large) & missing(lsr_mid)
tab address if jobtype == 1 & inrange(fsize, 2, 6) & !missing(indcode_large) & missing(lsr_regional), missing
save "rev_linked_sample.dta", replace

*************************************************************
* Apply the common complete-case restriction across both shortage measures and outcomes.

foreach var in age number_household spouse_exist edu_scale foe11 foe13 paid_vac tenured_years pub_soc fsize job job_cat indcode_mid indcode_large lsr_mid lsr_regional js worktime worktime_40 cynic it_5 it_6 it_7 it_8 switch switch_1 switch_2 female nonlaborinc_mon address wage_h wage_mon art59 {

    drop if missing(`var')

}

drop if age < 18

drop if age > 75

xtset pid year, yearly

keep age number_household spouse_exist edu_scale foe11 foe13 paid_vac tenured_years pub_soc fsize job job_cat indcode_mid indcode_large js worktime worktime_40 cynic it_5 it_6 it_7 it_8 switch switch_1 switch_2 female nonlaborinc_mon address wage_h wage_mon art59 indcode_9 indcode_10 indcode_9_mid indcode_10_mid indcode_large_9 indcode_large_10 pid year lsr_mid lsr_regional hentry_year htag hytag Ti_raw first_year last_year tag candidate18 ever_candidate18 hwaveent sample98 sample09 sample18 hhid

// (Dependent Variable Index)
lab var js "Job Satisfaction"
lab var cynic "Cynicism proxy (sum of four KLIPS items)"
lab var switch "Turnover intention proxy"

lab var it_5 "Satisfaction with job content"
lab var it_6 "Enthusiasm for current work"
lab var it_7 "Satisfaction with opportunities for personal growth"
lab var it_8 "Sense of reward from work"

lab var switch_1 "Intention to continue current work (job satisfaction item)"

lab var switch_2 "Intention to stay with current employer (commitment item)"

// (Working Environments)
lab var worktime "Weekly Working Hours"
lab var worktime_40 "Overtime Worker"
lab var wage_h "Hourly wage (KRW 1,000)"
lab var wage_mon "Monthly wage (KRW 10,000)"
lab var job "Level of Job Skill"
lab var foe11 "Temporary Contract"
lab var foe13 "Atypical Contract"
lab var pub_soc "Public employee (=1 for Public Worker)"
lab var tenured_years "Year of Tenure"
lab var address "Region of Workplace"
lab define lbl_fsize 1 "Less than 5 Employees" 2 "5 ~ 9 Employees" 3 "10 ~ 29 Employees" 4 "30 ~ 99 Employees" 5 "100 ~ 299 Employees" 6 "More or Equal to 300 Employees"
label values fsize lbl_fsize

lab var paid_vac "Paid Vacation Provided"

// (Demographic Characteristics)
lab var age "Age"
lab var female "Female"
lab var edu_scale "Years of Education"

// (Household Characteristics)
lab var number_household "Household Size"
lab var spouse_exist "Marital Status"
lab var nonlaborinc_mon "Monthly household nonlabor income"

* Compare initial and final panel coverage by cohort and entry year.

tab sample98 sample09, missing
tab sample09 sample18, missing

foreach s in sample98 sample09 sample18 {
    tab year `s', missing
}

* 3. Final sample identifiers
egen tag_final = tag(pid)
egen htag_final = tag(hhid)
egen hytag_final = tag(hhid year)

* 4. Final observation history
bysort pid (year): gen Ti_final = _N
bysort pid (year): gen first_year_final = year[1]
bysort pid (year): gen last_year_final = year[_N]

* 5. Household entry distribution
tab hentry_year if htag_final, missing

tab hentry_year sample09 if year == 2009 & hytag_final
tab hentry_year sample18 if year == 2018 & hytag_final

tab sample98 if hwaveent == 12 ///
    & year == 2009 & hytag_final, missing

tab sample98 sample09 if hwaveent == 21 ///
    & year == 2018 & hytag_final, missing

* 6. Individual observation history
tab first_year if tag_final
tab first_year_final if tag_final
tab Ti_final if tag_final

tabstat Ti_final if tag_final, by(first_year) ///
    stat(n mean sd min p50 max)

* 7. Comparison within the same individuals
tabstat Ti_raw Ti_final if tag_final, ///
    stat(n mean sd p50 min max)

tabstat Ti_raw Ti_final if tag_final, ///
    by(ever_candidate18) stat(n mean sd p50 min max)

* 8. Observation coverage and sample inclusion
gen Ti_max = 2023 - first_year + 1

gen coverage_raw = Ti_raw / Ti_max
gen coverage_final = Ti_final / Ti_max
gen retention_analysis = Ti_final / Ti_raw

tabstat coverage_raw coverage_final retention_analysis ///
    if tag_final, by(ever_candidate18) ///
    stat(n mean sd p50 min max)

* 9. Internal gaps in the panel
gen gap_raw = last_year - first_year + 1 - Ti_raw

gen gap_final = last_year_final - first_year_final ///
    + 1 - Ti_final

tabstat gap_raw gap_final if tag_final, ///
    by(ever_candidate18) stat(n mean sd p50 min max)

isid pid year
save "rev_final_sample.dta", replace
