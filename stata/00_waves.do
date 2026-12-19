* Harmonize KLIPS waves and audit panel entry

// Set panel variable list

local pvar "0101 0107 0108 0109 0110 0111 0112 0121 0201 0202 0203 0204 0205 0206 0211 0212 0301 0311 0314 0315 0341 0342 0352 0401 0402 0403 0501 0508 0601 0602 0605 0611 0612 0613 1003 1004 1006 1011 1012 1018 1019 1642 4105 4201 4202 4203 4204 4205 4301 4302 4303 4304 4305 4311 4312 4313 4314 4315 4316 4317 4318 4319 4321 4322 5501 6101 6102 6103 6501 6502 6503 6504 6505 6506 6508"

foreach i in 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 {
    use "../data/klips/klips`i'p.dta", clear

    * p**0101 --> p_0101
    foreach n of local pvar {

        cap noisily rename p`i'`n' p_`n'
        cap noisily replace p_`n' = . if p_`n' == -1
        }

    // Add wave and year variables

    gen pwave_obs = `i'
    lab var pwave_obs "Survey wave"

    gen year = `i'+1997
    lab var year "Survey year"

    // Household ID

    gen hhid = hhid`i'
    lab var hhid "Household ID"

    if `i'== 01 {
        gen wp_l=.
        gen wp_c=.
        replace wp_l = w`i'p
        replace wp_c = w`i'p
        }

    else {
        rename w`i'p_l wp_l
        rename w`i'p_c wp_c
        }

        // Apply weights (wave-specific), included for consistency, not used in analysis

        label var wp_l "Longitudinal weight (98 cohort)"
        label var wp_c "Cross-sectional weight (98 cohort)"

    if `i'== 12 {
        gen swp_l=.
        gen swp_c=.
        replace swp_l = sw`i'p
        replace swp_c = sw`i'p
        }

    else if `i'== 13 | `i'== 14 | `i'== 15 | `i'== 16 | `i'== 17 | `i'== 18 | `i'== 19 | `i'== 20 | `i'== 21 | `i'== 22 | `i'== 23 | `i'== 24 | `i'== 25 | `i'== 26 | `i'== 27 {
        rename sw`i'p_l swp_l
        rename sw`i'p_c swp_c
        }

    else {
        gen swp_l=.
        gen swp_c=.
        }

        label var swp_l "Longitudinal weight (09 integrated sample)"
        label var swp_c "Cross-sectional weight (09 integrated sample)"

    if `i'== 21 {
        gen nwp_l=.
        gen nwp_c=.
        replace nwp_l = nw`i'p
        replace nwp_c = nw`i'p
        }

    else if `i'== 22 | `i'== 23 | `i'== 24 | `i'== 25 | `i'== 26 | `i'== 27 {
        rename nw`i'p_l nwp_l
        rename nw`i'p_c nwp_c
        }

    else {
        gen nwp_l=.
        gen nwp_c=.
        }

        label var nwp_l "Longitudinal weight (18 integrated sample)"
        label var nwp_c "Cross-sectional weight (18 integrated sample)"

    /*Original household indicator (included for consistency, not used in analysis) */

    // sample09 variable is not available in waves 01 to 11
    if `i'== 01 | `i'== 02 | `i'== 03 | `i'== 04 | `i'== 05 | `i'== 06 | `i'== 07 | `i'== 08 | `i'== 09 | `i'== 10 | `i'== 11 {
        gen sample09 =.
        lab var sample09 "Original household indicator (09 integrated sample)"
        }

    // sample18 variable is not available in waves 01 to 20
    if `i'== 01 | `i'== 02 | `i'== 03 | `i'== 04 | `i'==05 | `i'== 06 | `i'== 07 | `i'== 08 | `i'== 09 | `i'== 10 | `i'== 11 | `i'== 12 | `i'== 13 | `i'== 14 | `i'== 15 | `i'== 16 | `i'== 17 | `i'== 18 | `i'== 19 | `i'== 20 {
        gen sample18 =.
        lab var sample18 "Original household indicator (18 integrated sample)"
        }

    keep pid hhid year pwave_obs sample98 sample09 sample18 jobtype p_* wp_l wp_c swp_l swp_c nwp_l nwp_c

    save p`i'_rev, replace
    }

// Merge all waves into panel dataset (Individual)

clear

// Load first wave (wave 09)
use p09_rev

// Append subsequent waves
append using p10_rev p11_rev p12_rev p13_rev p14_rev p15_rev p16_rev p17_rev p18_rev p19_rev p20_rev p21_rev p22_rev p23_rev p24_rev p25_rev p26_rev p27_rev

// Order variables: place p_* variables in numerical order
order p_*, sequential

// Move key variables to the front
order pid hhid year pwave_obs sample09 jobtype

// Sort observations by individual ID and year
sort pid hhid year

// Save final panel dataset
save individual_0927, replace

clear

* Household records: household size and five pairs of income indicators and amounts.

* 1.2 : Household data preparation

// Set panel variable list

local hvar "0150 2203 2204 2205 2206 2207 2208 2209 2210 2211 2212"

// Loop over KLIPS waves (09~27)

foreach i in 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 {
    use "../data/klips/klips`i'h.dta", clear

        * p**0101 --> p_0101
    foreach n of local hvar {

        cap noisily rename h`i'`n' h_`n'
        cap noisily replace h_`n' = . if h_`n' == -1
        }

    // Add wave and year variables
    gen hwave_obs = `i'
    lab var hwave_obs "Survey wave"

    gen year = `i'+1997
    lab var year "Survey year"

    // Household ID
    drop if hwave`i'~= 1

    gen hhid = hhid`i'
    lab var hhid "Household ID"
    sort hhid

    // Apply weights (wave-specific), included for consistency, not used in analysis

    rename w`i'h w_h

    if `i'== 01 | `i'== 02 | `i'== 03 | `i'== 04 | `i'== 05 | `i'== 06 | `i'== 07 | `i'== 08 | `i'== 09 | `i'== 10 | `i'== 11 {
        gen sw_h =.
        }
    else {
    rename sw`i'h sw_h
    }

    if `i' == 21 | `i' == 22 | `i' == 23 |`i' == 24 |`i' == 25 | `i'== 26 | `i'== 27 {
        rename nw`i'h nw_h
        }
    else {
        gen nw_h =.
        }

    lab var w_h "Household weight (98 cohort)"
    lab var sw_h "Household weight (09 integrated sample)"
    lab var nw_h "Household weight (18 integrated sample)"

    /*Original household indicator (, included for consistency, not used in analysis) */

    // sample18 variable is not available in waves 01 to 20
    if `i'== 01 | `i'== 02 | `i'== 03 | `i'== 04 | `i'== 05 | `i'== 06 | `i'== 07 | `i'== 08 | `i'== 09 | `i'== 10 | `i'== 11 | `i'== 12 | `i'== 13 | `i'== 14 | `i'== 15 | `i'== 16 | `i'== 17 | `i'== 18 | `i'== 19 | `i'== 20 {
        gen sample18 =.
        lab var sample18 "Original household indicator (18 integrated sample)"
        }

    // sample09 variable is not available in waves 01 to 11
    if `i'== 01 | `i'== 02 | `i'== 03 | `i'== 04 | `i'== 05 | `i'== 06 | `i'== 07 | `i'== 08 | `i'== 09 | `i'== 10 | `i'== 11 {
        gen sample09 =.
        lab var sample09 "Original household indicator (09 integrated sample)"
        }

    keep hhid year sample98 sample09 sample18 hwaveent hwave_obs h_* w_h sw_h nw_h

    save h`i'_rev, replace
    }

// Merge all waves into panel dataset (Household)

clear

use h09_rev

append using h10_rev h11_rev h12_rev h13_rev h14_rev h15_rev h16_rev h17_rev h18_rev h19_rev h20_rev h21_rev h22_rev h23_rev h24_rev h25_rev h26_rev h27_rev

order h_*, sequential
order hhid year hwave_obs

sort hhid year

save household_0927.dta, replace
