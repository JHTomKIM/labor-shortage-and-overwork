* Link preassembled KLIPS panels or the optional wave-level builds.
args scope source
local individual "../data/klips/individual_0827.dta"
local household "../data/klips/household_0827.dta"
if "`source'" == "waves" {
    local individual "individual_0927.dta"
    local household "household_0927.dta"
}

use "`individual'", clear
isid pid year
sort hhid pid year
merge m:1 hhid year using "`household'"
tab _merge
drop if _merge == 2
drop _merge

sort hhid year pid

* Restrict the panel to years covered by the external shortage series.

keep if inrange(year, 2009, 2023)

tab sample98 sample09, missing
tab sample09 sample18, missing

foreach s in sample98 sample09 sample18 {
    tab year `s', missing
}

* Household entry year
gen hentry_year = hwaveent + 1997 ///
    if !missing(hwaveent)

label var hentry_year "Household first entry year"

* Unique household and household-year tags
egen htag = tag(hhid)
egen hytag = tag(hhid year)

* Household entry distribution
tab hentry_year if htag, missing

* Household entry and integrated sample status
tab hentry_year sample09 if year == 2009 & hytag
tab hentry_year sample18 if year == 2018 & hytag

* Households entering in 2018
tab sample98 sample09 if hwaveent == 21 ///
    & year == 2018 & hytag, missing

bysort pid (year): gen Ti_raw = _N
bysort pid (year): gen first_year = year[1]
bysort pid (year): gen last_year = year[_N]

egen tag = tag(pid)

tab first_year if tag
tab Ti_raw if tag
tabstat Ti_raw if tag, by(first_year) ///
    stat(n mean sd min p50 max)

* Check 1998 sample membership among households entering in 2009.
tab sample98 if hwaveent == 12 ///
    & year == 2009 & hytag, missing

* Flag potential 2018 refreshment households and examine their panel histories.
gen byte candidate18 = year == 2018 ///
    & hwaveent == 21 ///
    & sample98 == 3 & sample09 == 3 ///
    & sample18 == 1

bysort pid: egen byte ever_candidate18 = max(candidate18)

tab first_year if tag & ever_candidate18

tabstat Ti_raw if tag, by(ever_candidate18) ///
    stat(n mean sd p50 min max)

save rev_sample_1226.dta, replace
