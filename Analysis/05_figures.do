* Thesis Figure 4. Fractional polynomial fit and confidence interval.
twoway fpfitci js_composite worktime, estopts(vce(cluster pid)) ///
    xtitle("Weekly working hours") ytitle("Job satisfaction") ///
    legend(position(12) rows(1)) xline(40)
graph export "04-hours-satisfaction.png", width(2400) replace

* Reuse one temporary snapshot. Never overwrite the input panel.
tempfile fitted
save "`fitted'", replace
* Store low-instrument CDFs.
forvalues c = 1/4 {
    use "`fitted'", clear
    keep if cluster == `c' & !missing(xb_worktime, labor_shortage_rate)
    gen double bin = round(10 * xb_worktime)
    xtile lsr_q = labor_shortage_rate, nq(4)
    gen low_IV = lsr_q == 1
    keep if low_IV == 1
    gen one = 1
    collapse (sum) N=one, by(bin)
    sort bin
    gen cum_low = sum(N)
    gen total_low = cum_low[_N]
    gen cdf_low = cum_low / total_low
    tempfile low`c'
    save `low`c'', replace
}

* Store high-instrument CDFs.
forvalues c = 1/4 {
    use "`fitted'", clear
    keep if cluster == `c' & !missing(xb_worktime, labor_shortage_rate)
    gen double bin = round(10 * xb_worktime)
    xtile lsr_q = labor_shortage_rate, nq(4)
    gen high_IV = lsr_q == 4
    keep if high_IV == 1
    gen one = 1
    collapse (sum) N=one, by(bin)
    sort bin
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
    * As in the thesis, differences require both CDF values at the bin.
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
replace bin = bin / 10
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
    xtitle("Fitted Working Hours (rounded to 0.1 hours)", size(small)) ///
    legend(order(1 "Cluster 1 (Reference)" 2 "Cluster 2" 3 "Cluster 3" 4 "Cluster 4") ///
           row(1) position(12) size(small) region(lstyle(none)))

graph export "08-cdf-gaps.png", width(2400) replace

twoway ///
    (line weight bin if cluster==1 & bin > 25, lcolor(blue) lpattern(dot)) ///
    (line weight bin if cluster==2 & bin > 25, lcolor(green) lpattern(dash)) ///
    (line weight bin if cluster==3 & bin > 25, lcolor(orange) lpattern(dash)) ///
    (line weight bin if cluster==4 & bin > 25, lcolor(red) lpattern(dash)), ///
    xlabel(25(5)55, labsize(small)) ///
    xscale(range(25 55)) ///
    ytitle("Normalized CDF gap", size(small)) ///
    xtitle("Fitted Working Hours (rounded to 0.1 hours)", size(small)) ///
    legend(order(1 "Cluster 1 (Reference)" 2 "Cluster 2" 3 "Cluster 3" 4 "Cluster 4") ///
           row(1) position(12) size(small) region(lstyle(none)))

graph export "08-normalized-weights.png", width(2400) replace
save "acr.dta", replace

* Within-cluster comparisons

forvalues c = 1/4 {
    use "`fitted'", clear
    keep if cluster == `c' & !missing(xb_worktime, labor_shortage_rate)
    gen double bin = round(10 * xb_worktime)
    gen one = 1
    collapse (sum) N=one, by(bin)
    sort bin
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

replace bin = bin / 10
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
    title("Fitted-hour CDFs: Cluster 1 vs others")

graph export "08-between-clusters.png", width(2400) replace
save "acr_intra.dta", replace

use "`fitted'", clear
