* Thesis analysis. Start at the repository root with a fresh Stata session.
version 17
args mode
if "`mode'" == "" local mode all
if !inlist("`mode'", "all", "check", "summary", "models", "figures") {
    display as error "Choose check, all, summary, models or figures."
    exit 198
}
local root "`c(pwd)'"
local stages 01_descriptives 02_hours 03_satisfaction 04_predictors 05_figures
if "`mode'" == "summary" local stages 01_descriptives
if "`mode'" == "models" local stages 02_hours 03_satisfaction 04_predictors
if "`mode'" == "figures" local stages 04_predictors 05_figures
foreach stage of local stages {
    confirm file "Analysis/`stage'.do"
}
local packages eststo esttab estpost
if "`mode'" != "summary" local packages `packages' ftools reghdfe
if inlist("`mode'", "all", "models", "check") local packages `packages' feologit
foreach cmd of local packages {
    which `cmd'
}
confirm file "data/thesis/final_data_lsr.dta"
if c(changed) {
    display as error "Save the data in memory before starting the thesis analysis."
    exit 4
}
use "data/thesis/final_data_lsr.dta", clear
isid pid year
xtset pid year
local required pid year cluster worktime worktime_40 js_composite labor_shortage_rate wage_h age edu_scale number_household spouse_exist nonlaborinc_mon foe11 foe13 paid_vac pub_soc tenured_years job fsize address
if "`mode'" != "figures" local required `required' workday workhour industry
if inlist("`mode'", "summary", "all", "check") local required `required' female wage_mon js_reward js_value js_workenvironment js_community js_worktime
foreach v of local required {
    confirm numeric variable `v', exact
}
assert inlist(cluster,1,2,3,4) if !missing(cluster)
assert inlist(worktime_40,0,1) if !missing(worktime_40)
if "`mode'" == "check" {
    display as result "Thesis panel and command checks passed."
    exit 0
}
capture mkdir "output"
capture mkdir "output/thesis"
cd "output/thesis"
capture noisily log using "analysis_`mode'.log", text replace name(thesis_run)
local rc = _rc
if !`rc' {
    foreach stage of local stages {
        display as text "Running `stage'"
        capture noisily do "`root'/Analysis/`stage'.do" `mode'
        local rc = _rc
        if `rc' {
            continue, break
        }
    }
    log close thesis_run
}
cd "`root'"
if `rc' exit `rc'
display as result "Finished. See output/thesis/."
