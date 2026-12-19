* Burnout from Overwork | Joonghoe Kim
* Launch from the repository root in a fresh Stata session.
* Run do 00_master.do check to validate file availability only.
args mode scope source
if "`scope'" == "" local scope standard
if "`source'" == "" local source panels
if !inlist("`mode'", "", "check", "build") | !inlist("`scope'", "standard", "full") | !inlist("`source'", "panels", "waves") {
    display as error "Usage: do 00_master.do [check|build] [standard|full] [panels|waves]"
    exit 198
}
local root "`c(pwd)'"
local stages 01_panel 02_variables 03_shortages 04_linkage
if "`source'" == "waves" local stages 00_waves `stages'
foreach stage of local stages {
    confirm file "stata/`stage'.do"
}
local absent 0
if "`source'" == "panels" {
    foreach unit in individual household {
        capture confirm file "data/klips/`unit'_0827.dta"
        if _rc {
            display as error "Missing: data/klips/`unit'_0827.dta"
            local ++absent
        }
    }
}
else {
    forvalues w = 9/27 {
        local wave : display %02.0f `w'
        foreach type in p h {
            local f "data/klips/klips`wave'`type'.dta"
            capture confirm file "`f'"
            if _rc {
                display as error "Missing: `f'"
                local ++absent
            }
        }
    }
}
foreach series in national_lsr national_mid national_size regional_lsr regional_size {
    local early 2009_2017
    if inlist("`series'", "national_mid", "regional_size") {
        local early 2009_2012 2013_2017
    }
    foreach span in `early' 2018_2020 2021_2023 {
        if "`scope'" == "standard" & "`series'" == "national_size" & "`span'" != "2009_2017" {
            continue
        }
        local f "data/olfse/`series'_`span'.csv"
        capture confirm file "`f'"
        if _rc {
            display as error "Missing: `f'"
            local ++absent
        }
    }
}
if `absent' {
    display as error "Missing input files: `absent'. See README.md."
    exit 601
}
display as result "Required inputs found for `source' / `scope'."
if "`mode'" == "check" {
    exit 0
}
if c(changed) {
    display as error "Save your changes or start a new session before running."
    exit 4
}
capture mkdir "output"
cd "output"
capture noisily log using "panel_build.log", name(panelbuild) text replace
local rc = _rc
if !`rc' {
    foreach stage of local stages {
        display as text "Running `stage'"
        capture noisily do "`root'/stata/`stage'.do" `scope' `source'
        local rc = _rc
        if `rc' {
            continue, break
        }
    }
    log close panelbuild
}
cd "`root'"
if `rc' {
    exit `rc'
}
display as result "Completed: output/rev_final_sample.dta"
