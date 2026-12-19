* Build annual labor shortage series from half-year exports.
args scope
local later national_lsr national_mid regional_lsr regional_size
if "`scope'" == "full" local later `later' national_size

* Occupational Labor Force Survey at Establishments (OLFSE)

* Half-year columns run from the latest semester to the earliest.
local half_2018_2020 lsr2020h2 lsr2020h1 lsr2019h2 lsr2019h1 lsr2018h2 lsr2018h1
local half_2021_2023 lsr2023h2 lsr2023h1 lsr2022h2 lsr2022h1 lsr2021h2 lsr2021h1

foreach category of local later {

    * Each series has its own cell identifier.
    if "`category'" == "national_lsr"  local key indcode_large
    if "`category'" == "national_mid"  local key indcode_mid fsize
    if "`category'" == "national_size" local key indcode_large fsize
    if "`category'" == "regional_lsr"  local key address indcode_large
    if "`category'" == "regional_size" local key address indcode_large fsize

    foreach period in 2018_2020 2021_2023 {

        import delimited using "../data/olfse/`category'_`period'.csv", ///
            varnames(2) encoding("utf-8") clear

        * Match headers by name because size and industry can switch positions.
        unab sido_col : 시도별*
        rename `sido_col' address_raw
        rename 산업분류별 industry_raw
        rename 규모별 fsize_raw

        ds address_raw industry_raw fsize_raw, not
        rename (`r(varlist)') (`half_`period'')

        gen byte ksic_rev = 10

        * Read the initial section letter, e.g. C for manufacturing.
        gen str1 indcode_large = usubstr(ustrtrim(industry_raw), 1, 1)
        assert regexm(indcode_large, "^[B-NP-S]$")

        * Convert the two digits after the section letter to KLIPS division units.
        if "`category'" == "national_mid" {
            gen str2 ksic_division = usubstr(ustrtrim(industry_raw), 2, 2)
            assert regexm(ksic_division, "^[0-9][0-9]$")
            gen int indcode_mid = 10 * real(ksic_division)
        }

        * Shift OLFSE size bands 1-5 to KLIPS bands 2-6.
        if inlist("`category'", "national_size", "regional_size", "national_mid") {
            assert ustrregexm(ustrtrim(fsize_raw), "^[1-5]규모")
            gen byte fsize = real(usubstr(ustrtrim(fsize_raw), 1, 1)) + 1

            label define fsize_lbl 2 "5-9 employees" 3 "10-29 employees" 4 "30-99 employees" ///
                                   5 "100-299 employees" 6 "300+ employees"
            label values fsize fsize_lbl
        }

        * Match Korean place names to KLIPS workplace codes, including alternate spellings.
        if inlist("`category'", "regional_lsr", "regional_size") {
            tempvar sido
            gen `sido' = ustrtrim(address_raw)

            gen byte address = .
            replace address =  1 if `sido' == "서울특별시"
            replace address =  2 if `sido' == "부산광역시"
            replace address =  3 if `sido' == "대구광역시"
            replace address =  4 if `sido' == "대전광역시"
            replace address =  5 if `sido' == "인천광역시"
            replace address =  6 if `sido' == "광주광역시"
            replace address =  7 if `sido' == "울산광역시"
            replace address =  8 if `sido' == "경기도"
            replace address =  9 if inlist(`sido', "강원도", "강원특별자치도")
            replace address = 10 if `sido' == "충청북도"
            replace address = 11 if `sido' == "충청남도"
            replace address = 12 if inlist(`sido', "전라북도", "전북특별자치도")
            replace address = 13 if `sido' == "전라남도"
            replace address = 14 if `sido' == "경상북도"
            replace address = 15 if `sido' == "경상남도"
            replace address = 16 if inlist(`sido', "제주도", "제주특별자치도")
            replace address = 19 if inlist(`sido', "세종", "세종특별자치시")

            list address_raw if missing(address), noobs
            assert !missing(address)
            drop `sido'

            label variable address "Workplace region (KLIPS province code)"
        }
        else {
            assert address_raw == "전국"
            drop address_raw
        }

        isid `key'
        save "`category'_`period'.dta", replace
    }

    * Join consecutive periods within the same classification revision.
    merge 1:1 `key' using "`category'_2018_2020.dta"

    * Report cells observed in only one period and retain them.
    list `key' _merge if _merge != 3, noobs
    drop _merge *_raw

    isid `key'
    assert ksic_rev == 10
    order `half_2021_2023' `half_2018_2020', last

    save "`category'_2018_2023.dta", replace

}

* KSIC Rev. 9 source files, 2009-2017

foreach category in national_lsr national_mid national_size regional_lsr regional_size {

    * Two series use separate files before and after 2012.
    local periods 2009_2017
    if inlist("`category'", "national_mid", "regional_size") {
        local periods 2009_2012 2013_2017
    }

    if "`category'" == "national_lsr"  local key indcode_large
    if "`category'" == "national_mid"  local key indcode_mid fsize
    if "`category'" == "national_size" local key indcode_large fsize
    if "`category'" == "regional_lsr"  local key address indcode_large
    if "`category'" == "regional_size" local key address indcode_large fsize

    foreach period of local periods {

        display as text "Reading: `category'_`period'.csv"

        import delimited using "../data/olfse/`category'_`period'.csv", ///
            varnames(2) encoding("utf-8") clear

        * The province header varies across source files.
        unab sido_col : 시도별*
        rename `sido_col' address_raw
        rename 산업분류별 industry_raw
        rename 규모별 fsize_raw

        * Construct half-year names in descending order.
        local first = real(substr("`period'", 1, 4))
        local last  = real(substr("`period'", 6, 4))

        local halfvars
        forvalues year = `last'(-1)`first' {
            local halfvars `halfvars' lsr`year'h2 lsr`year'h1
        }

        * Stop if the observed number of columns differs from the expected number.
        ds address_raw industry_raw fsize_raw, not
        local oldvars `r(varlist)'
        local n_old : word count `oldvars'
        local n_new : word count `halfvars'

        if `n_old' != `n_new' {
            display as error "`category'_`period': found `n_old' columns, expected `n_new' half-years"
            describe, simple
            exit 198
        }

        rename (`oldvars') (`halfvars')

        gen byte ksic_rev = 9

        gen str1 indcode_large = usubstr(ustrtrim(industry_raw), 1, 1)
        assert regexm(indcode_large, "^[B-NP-S]$")

        * Convert division strings to the same numeric scale as KLIPS.
        if "`category'" == "national_mid" {
            gen str2 ksic_division = usubstr(ustrtrim(industry_raw), 2, 2)
            assert regexm(ksic_division, "^[0-9][0-9]$")
            gen int indcode_mid = 10 * real(ksic_division)
        }

        * Align size codes with KLIPS.
        if inlist("`category'", "national_size", "regional_size", "national_mid") {
            assert ustrregexm(ustrtrim(fsize_raw), "^[1-5]규모")
            gen byte fsize = real(usubstr(ustrtrim(fsize_raw), 1, 1)) + 1

            label define fsize_lbl 2 "5-9 employees" 3 "10-29 employees" 4 "30-99 employees" ///
                                   5 "100-299 employees" 6 "300+ employees"
            label values fsize fsize_lbl
        }

        * Convert province names to workplace codes.
        if inlist("`category'", "regional_lsr", "regional_size") {
            replace address_raw = ustrtrim(address_raw)

            gen byte address = .
            replace address =  1 if address_raw == "서울특별시"
            replace address =  2 if address_raw == "부산광역시"
            replace address =  3 if address_raw == "대구광역시"
            replace address =  4 if address_raw == "대전광역시"
            replace address =  5 if address_raw == "인천광역시"
            replace address =  6 if address_raw == "광주광역시"
            replace address =  7 if address_raw == "울산광역시"
            replace address =  8 if address_raw == "경기도"
            replace address =  9 if inlist(address_raw, "강원도", "강원특별자치도")
            replace address = 10 if address_raw == "충청북도"
            replace address = 11 if address_raw == "충청남도"
            replace address = 12 if inlist(address_raw, "전라북도", "전북특별자치도")
            replace address = 13 if address_raw == "전라남도"
            replace address = 14 if address_raw == "경상북도"
            replace address = 15 if address_raw == "경상남도"
            replace address = 16 if inlist(address_raw, "제주도", "제주특별자치도")
            replace address = 19 if inlist(address_raw, "세종", "세종특별자치시")

            list address_raw if missing(address), noobs
            assert !missing(address)
            label variable address "Workplace region (KLIPS province code)"
        }
        else {
            assert ustrtrim(address_raw) == "전국"
        }

        isid `key'
        drop *_raw
        order `halfvars', last

        save "`category'_`period'.dta", replace
    }

    * Combine the two earlier source periods.
    if inlist("`category'", "national_mid", "regional_size") {
        merge 1:1 `key' using "`category'_2009_2012.dta"

        * Report unmatched cells without dropping them.
        list `key' _merge if _merge != 3, noobs
        drop _merge

        isid `key'
        assert ksic_rev == 9

        save "`category'_2009_2017.dta", replace
    }
}

* Annualize each series within its KSIC revision.
* lsr2017 = (lsr2017h1 + lsr2017h2) / 2
* Both half-years must be observed. A missing half-year yields a missing annual rate.

foreach category in national_lsr national_mid national_size regional_lsr regional_size {

    if "`category'" == "national_lsr"  local key indcode_large
    if "`category'" == "national_mid"  local key indcode_mid fsize
    if "`category'" == "national_size" local key indcode_large fsize
    if "`category'" == "regional_lsr"  local key address indcode_large
    if "`category'" == "regional_size" local key address indcode_large fsize

    local annual_periods 2009_2017 2018_2023
    if "`category'" == "national_size" & "`scope'" != "full" local annual_periods 2009_2017
    foreach period of local annual_periods {

        display as text "Annualizing: `category'_`period'.dta"
        use "`category'_`period'.dta", clear
        isid `key'

        local first = real(substr("`period'", 1, 4))
        local last  = real(substr("`period'", 6, 4))

        * Process the most recent year first.
        forvalues y = `last'(-1)`first' {
            local h1 lsr`y'h1
            local h2 lsr`y'h2

            foreach v in `h1' `h2' {
                confirm variable `v', exact
                capture confirm string variable `v'
                if !_rc {
                    destring `v', replace
                    confirm numeric variable `v'
                }
            }

            gen double lsr`y' = (`h1' + `h2') / 2
            label variable lsr`y' "Annual labor shortage rate, `y' (mean of both half-years, %)"
            drop `h1' `h2'
        }

        save "`category'_`period'_annual_wide.dta", replace
    }
}

* Reshape annual rates to one record per cell and year.

foreach category in national_lsr national_mid national_size regional_lsr regional_size {

    if "`category'" == "national_lsr"  local key indcode_large
    if "`category'" == "national_mid"  local key indcode_mid fsize
    if "`category'" == "national_size" local key indcode_large fsize
    if "`category'" == "regional_lsr"  local key address indcode_large
    if "`category'" == "regional_size" local key address indcode_large fsize

    local annual_periods 2009_2017 2018_2023
    if "`category'" == "national_size" & "`scope'" != "full" local annual_periods 2009_2017
    foreach period of local annual_periods {

        use "`category'_`period'_annual_wide.dta", clear
        isid `key'

        local first = real(substr("`period'", 1, 4))
        local last  = real(substr("`period'", 6, 4))
        local n_wide = _N

        * lsr2009, lsr2010, ... → year, lsr
        reshape long lsr, i(`key') j(year)

        * Check key uniqueness and row counts, retaining missing rates.
        isid `key' year, sort
        assert inrange(year, `first', `last')
        assert _N == `n_wide' * (`last' - `first' + 1)

        label variable year "Survey year"
        label variable lsr  "Annual labor shortage rate (mean of both half-years, %)"
        order `key' year lsr ksic_rev

        save "`category'_`period'_annual_long.dta", replace
    }
}
