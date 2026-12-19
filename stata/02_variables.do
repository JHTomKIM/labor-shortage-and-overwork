* Construct worker characteristics, industry codes and outcomes

* Worker and household characteristics

qui gen female = 0 if p_0101== 1
qui replace female = 1 if p_0101==2
tab female
lab var female "Female (0 = male, 1 = female)"

rename p_0107 age

rename h_0150 number_household

* Code the spouse indicator from marital status (p_5501).

gen spouse_exist=1 if p_5501 == 2
replace spouse_exist=0 if p_5501 != 2

lab var spouse_exist "Spouse present"

* Monthly nonlabor income: distinguish nonreceipt from missing amounts.

rename h_2203 inc_my_mon
lab var inc_my_mon "Received financial income last month"
rename h_2205 inc_py_mon
lab var inc_py_mon "Received real estate income last month"
rename h_2207 inc_iy_mon
lab var inc_iy_mon "Received social insurance benefits last month"
rename h_2209 inc_ty_mon
lab var inc_ty_mon "Received transfers last month"
rename h_2211 inc_oy_mon
lab var inc_oy_mon "Received other income last month"

foreach i in my_mon py_mon iy_mon ty_mon oy_mon {
    replace inc_`i' = 0 if inc_`i' == 2
}

* Assign zero only for reported nonreceipt before adding components.

rename h_2204 inc_m_mon
rename h_2206 inc_p_mon
rename h_2208 inc_i_mon
rename h_2210 inc_t_mon
rename h_2212 inc_o_mon

lab var inc_m_mon "Monthly financial income"
lab var inc_p_mon "Monthly real estate income"
lab var inc_i_mon "Monthly social insurance benefits"
lab var inc_t_mon "Monthly transfers"
lab var inc_o_mon "Monthly other income"

foreach i in inc_m inc_p inc_i inc_t inc_o {
    replace `i'_mon = 0 if `i'y_mon == 0
}

egen nonlaborinc_mon = rowtotal(inc_m_mon inc_p_mon inc_i_mon inc_t_mon inc_o_mon),mis

lab var nonlaborinc_mon "Monthly household nonlabor income"

* Weekly working hours and the 40-hour threshold

* Regular schedule without additional hours.
gen worktime=p_1006 if p_1003==1 & p_1011==1

* Add overtime reported per week.
replace worktime=p_1006 + p_1012 if p_1003==1 & (p_1011==2 & p_1019==1)

* Convert monthly overtime to weekly hours using 4.3 weeks per month.
replace worktime=p_1006 + p_1012/4.3 if p_1003==1 & (p_1011==2 & p_1019==2)

* Use reported average hours for workers without a regular schedule.
replace worktime=p_1004 if p_1003==2

lab var worktime "Weekly hours worked"

* Exclude weekly totals exceeding 168 hours.

drop if worktime > 168 & !missing(worktime)

gen worktime_40 = (worktime > 40)

replace worktime_40 = . if worktime == .

lab var worktime_40 "More than 40 hours per week"

* Convert monthly earnings to an hourly rate using observed weekly hours.

// p**1642

gen wage_mon = p_1642

lab var wage_mon "Monthly wage (KRW 10,000)"

gen wage_week = (wage_mon/4.3)

gen wage_h = (wage_week/worktime)

replace wage_h = wage_h*10

replace wage_h = round(wage_h, 0.0001)

lab var wage_h "Hourly wage (KRW 1,000)"

* Workplace location

rename p_0311 address

* Workplace size: use reported head counts where available.

gen fsize = p_0403  if p_0403 ~=.

gen temp = p_0402 if p_0211==1
replace fsize = 1 if  temp >=   1 & temp  <  5
replace fsize = 2 if  temp >=   5 & temp  <  10
replace fsize = 3 if  temp >=  10 & temp  <  30
replace fsize = 4 if  temp >=  30 & temp  <  50
replace fsize = 5 if  temp >=  50 & temp  <  70
replace fsize = 6 if  temp >=  70 & temp  <  100
replace fsize = 7 if  temp >= 100 & temp  <  300
replace fsize = 8 if  temp >= 300 & temp  <  500
replace fsize = 9 if  temp >= 500 & temp  < 1000
replace fsize =10 if  temp >=1000 & temp  <100000
drop temp

* Collapse size bands to match OLFSE. Exclude the smallest band and code 11.

replace fsize = 4 if fsize == 5 | fsize == 6
replace fsize = 5 if fsize == 7
replace fsize = 6 if fsize == 8 | fsize == 9 | fsize == 10

drop if fsize == 11 | fsize == 1

tab fsize

* Public-sector indicator

gen pub_soc=.

replace pub_soc = 0 if p_0401 == 1
replace pub_soc = 1 if p_0401 == 3
replace pub_soc = 1 if p_0401 == 5
replace pub_soc = 0 if p_0401 == 2
replace pub_soc = 0 if p_0401 == 4
replace pub_soc = 0 if p_0401 == 6
replace pub_soc = 0 if p_0401 == 7
replace pub_soc = 0 if p_0401 == 8

* Contingent employment includes fixed-term and other temporary arrangements.

qui gen foe111=0 if jobtype==1
qui replace foe111=1 if p_0501==1 & jobtype==1
tab foe111
label var foe111 "Fixed-term employee"

* Use expected job continuity and reasons for insecurity for contracts without a fixed term.

qui gen foe112=0 if jobtype==1
qui replace foe112=1 if p_0501==2 & p_0601==1 & p_0602==2 & jobtype==1
qui replace foe112=1 if p_0501==2 & p_0601==2 & (p_0605==1 | p_0605==2 | p_0605==3 | p_0605==4 | p_0605==5 | p_0605==6) & jobtype==1
tab foe112
label var foe112 "Contingent employee without a fixed term"

qui gen foe11 = 0 if jobtype==1
qui replace foe11 = 1 if foe111+foe112 > 0 & jobtype==1
tab foe11
label var foe11 "Contingent employee"

* Atypical employment includes five potentially overlapping arrangements.

* Agency placement

qui gen foe131=0 if jobtype==1
qui replace foe131=1 if p_0611==2 & jobtype==1
tab foe131
label var foe131 "Temporary agency worker"

* Subcontracted services

qui gen foe132=0 if jobtype==1
qui replace foe132=1 if p_0611==3 & jobtype==1
tab foe132
label var foe132 "Subcontracted worker"

* Dependent contracting

qui gen foe133=0 if jobtype==1
qui replace foe133=1 if p_0612==1 & jobtype==1
tab foe133
label var foe133 "Dependent contractor"

* Home-based work

qui gen foe134=0 if jobtype==1
qui replace foe134=1 if p_0613==1 & jobtype==1
tab foe134
label var foe134 "Home-based worker"

* On-call or day labor

qui gen foe135=0 if jobtype==1
qui replace foe135=1 if p_0508==1 & jobtype==1
tab foe135
label var foe135 "On-call or day laborer"

qui gen foe13=0 if jobtype==1
qui replace foe13 = 1 if foe131+foe132+foe133+foe134+foe135 > 0 & jobtype==1
tab foe13
label var foe13 "Atypical employment"

* Map schooling levels and grades to years of education.

gen level = p_0112
recode p_0110(1/2=0)(3=6)(4=9)(5=12)(6=14)(7=16)(8=18)(9=21), gen(edu_scale)

replace edu_scale=1 if p_0110==3 & p_0112==1
replace edu_scale=2 if p_0110==3 & p_0112==2
replace edu_scale=3 if p_0110==3 & p_0112==3
replace edu_scale=4 if p_0110==3 & p_0112==4
replace edu_scale=5 if p_0110==3 & p_0112==5
replace edu_scale=6 if p_0110==3 & p_0112==6

replace edu_scale=7 if p_0110==4 & p_0112==1
replace edu_scale=8 if p_0110==4 & p_0112==2
replace edu_scale=9 if p_0110==4 & p_0112==3

replace edu_scale=10 if p_0110==5 & p_0112==1
replace edu_scale=11 if p_0110==5 & p_0112==2
replace edu_scale=12 if p_0110==5 & p_0112==3

replace edu_scale=13 if p_0110==6 & p_0112==1
replace edu_scale=14 if p_0110==6 & p_0112==2

replace edu_scale=13 if p_0110==7 & p_0112==1
replace edu_scale=14 if p_0110==7 & p_0112==2
replace edu_scale=15 if p_0110==7 & p_0112==3
replace edu_scale=16 if p_0110==7 & p_0112==4

replace edu_scale=17 if p_0110==8 & p_0112==1
replace edu_scale=18 if p_0110==8 & p_0112==2

replace edu_scale=19 if p_0110==9 & p_0112==1
replace edu_scale=20 if p_0110==9 & p_0112==2
replace edu_scale=21 if p_0110==9 & p_0112==3

mvdecode edu_scale, mv(-1)

lab var edu_scale "Years of schooling"
tab edu_scale

* Inspect grades outside typical ranges. Exclude missing values from upper-tail checks.

count if p_0110==3 & (p_0112 >=7 & p_0112 !=.)
count if p_0110==4 & (p_0112 >=4 & p_0112 !=.)
count if p_0110==5 & (p_0112 >=4 & p_0112 !=.)
count if p_0110==6 & (p_0112 >=3 & p_0112 !=.)
count if p_0110==7 & (p_0112 >=4 & p_0112 !=.)
count if p_0110==8 & (p_0112 >=3 & p_0112 !=.)
count if p_0110==9 & (p_0112 >=4 & p_0112 !=.)

* Industry codes: KSIC Rev. 9 in 2009-2017 and Rev. 10 in 2018-2023.

* Section boundaries differ between revisions. Use the appropriate crosswalk for each year.

gen indcode_org = p_0342
gen indcode_9 = p_0341 if inrange(year, 2009, 2017)
gen indcode_10 = p_0342 if year >= 2018

* Exclude agriculture, forestry and fishing.

drop if indcode_9 < 50 | indcode_10 < 50

gen indcode = .
gen indcode_mid =.

foreach c in indcode_9 indcode_10 {

    egen `c'_mid = cut(`c'), at(50(10)1000)

    * Exclude codes 970 and 990 for household and extraterritorial activities.

    drop if `c'_mid == 970 | `c'_mid == 990

    * Public administration has no matching shortage series.

    drop if `c'_mid == 840

    replace indcode = `c' if `c' ~=.
    replace indcode_mid = `c'_mid if `c'_mid ~=.

}

* KSIC Rev. 9 division-to-section mapping

local ksic9_B 50 60 70 80
local ksic9_C 100 110 120 130 140 150 160 170 180 190 ///
             200 210 220 230 240 250 260 270 280 290 ///
             300 310 320 330
local ksic9_D 350 360
local ksic9_E 370 380 390
local ksic9_F 410 420
local ksic9_G 450 460 470
local ksic9_H 490 500 510 520
local ksic9_I 550 560
local ksic9_J 580 590 600 610 620 630
local ksic9_K 640 650 660
local ksic9_L 680 690
local ksic9_M 700 710 720 730
local ksic9_N 740 750
local ksic9_P 850
local ksic9_Q 860 870
local ksic9_R 900 910
local ksic9_S 940 950 960

* KSIC Rev. 10 division-to-section mapping

local ksic10_B 50 60 70 80
local ksic10_C 100 110 120 130 140 150 160 170 180 190 ///
              200 210 220 230 240 250 260 270 280 290 ///
              300 310 320 330 340
local ksic10_D 350
local ksic10_E 360 370 380 390
local ksic10_F 410 420
local ksic10_G 450 460 470
local ksic10_H 490 500 510 520
local ksic10_I 550 560
local ksic10_J 580 590 600 610 620 630
local ksic10_K 640 650 660
local ksic10_L 680
local ksic10_M 700 710 720 730
local ksic10_N 740 750 760
local ksic10_P 850
local ksic10_Q 860 870
local ksic10_R 900 910
local ksic10_S 940 950 960

gen str1 indcode_large = ""

foreach s in B C D E F G H I J K L M N P Q R S {

    foreach c of local ksic9_`s' {
        replace indcode_large = "`s'" ///
            if indcode_mid == `c' & inrange(year, 2009, 2017)
    }

    foreach c of local ksic10_`s' {
        replace indcode_large = "`s'" ///
            if indcode_mid == `c' & inrange(year, 2018, 2024)
    }
}

label variable indcode_large "KSIC section (Rev. 9 through 2017, Rev. 10 thereafter)"

* Distinguish an unmapped division from a missing source code.
tab year indcode_mid if !missing(indcode_mid) & indcode_large == "", missing

tab year indcode_large, missing

tab year indcode_mid if inrange(year, 2009, 2023) ///
    & !missing(indcode_mid) & missing(indcode_large), missing

tab year if inrange(year, 2009, 2023) ///
    & missing(indcode_mid)

gen indcode_large_9 = indcode_large if year >= 2009 & year < 2018

lab var indcode_large_9 "KSIC Rev. 9 section (2009-2017)"

gen indcode_large_10 = indcode_large if year >= 2018 & year < 2024

lab var indcode_large_10 "KSIC Rev. 10 section (2018-2023)"

* Occupations: map the nine major groups to three skill levels.

egen job_cat = cut(p_0352), at(100(100)1000)

tab job_cat, gen(job_cat)

rename (job_cat1 job_cat2 job_cat3 job_cat4 job_cat5 job_cat6 job_cat7 job_cat8 job_cat9) (job_manager job_professional job_clerk job_service job_sale job_skilledagr job_skilledcraft job_assembler job_unskilled)

lab var job_manager "Manager"
lab var job_professional "Professionals and Related Workers"
lab var job_clerk "Clerk"
lab var job_service "Service Workers"
lab var job_sale "Sales Workers"
lab var job_skilledagr "Skilled Agricultural, Forestry and Fishery Workers"
lab var job_skilledcraft "Craft and Related Trades Workers"
lab var job_assembler "Equipment, Machine Operating and Assembling Workers"
lab var job_unskilled "Elementary Workers"

gen job = 3 if job_cat == 100
replace job = 3 if job_cat == 200
replace job = 2 if job_cat == 300
replace job = 1 if job_cat == 400
replace job = 2 if job_cat == 500
replace job = 1 if job_cat == 600
replace job = 2 if job_cat == 900
replace job = 2 if job_cat == 700
replace job = 1 if job_cat == 800

lab define lbl_job 1 "Low-Skilled" 2 "Middle-Skilled" 3 "High-Skilled"

tab job, gen(job_d)

label values job lbl_job

rename p_0352 jobcode

lab var job_cat "Korean Standard Classification of Occupations, 7th revision"
lab var jobcode "Job Classification (7th)"

* Paid leave availability

foreach var in p_4105 {
    replace `var' =. if `var' == 3
    replace `var' = 0 if `var' == 2
}

rename p_4105 paid_vac

* Tenure includes the year of entry.

rename p_0301 entrance_year
gen tenured_years = (year+1)-entrance_year

* Worker outcomes

* Construct a four-item proxy for cynicism. These KLIPS items only approximate the proposed constructs.

* Job content differs from perceived importance. Enthusiasm and reward require reverse coding.
* The remaining item measures opportunities for personal growth.

* Separate attachment to the work from attachment to the employer. Reverse both items before summing.

* Job satisfaction is the mean of all five responses. Require complete responses.

*Negative Scale Prep

gen it_5 = p_4313
gen it_6 = p_4302
gen it_7 = p_4316
gen it_8 = p_4304

foreach x in 6 8 {
    recode it_`x' (1=5) (2=4) (3=3) (4=2) (5=1)
    }

egen cynic = rowtotal(it_5 it_6 it_7 it_8)

foreach m in it_5 it_6 it_7 it_8 {

    replace cynic = . if `m' == .

}

gen switch_1 = p_4305
gen switch_2 = p_4205

foreach x in 1 2 {
    recode switch_`x' (1=5) (2=4) (3=3) (4=2) (5=1)
    }

egen switch = rowtotal(switch_1 switch_2)

foreach m in switch_1 switch_2 {

    replace switch = . if `m' == .

}

lab var p_4301 "I am satisfied with my current work"
lab var p_4302 "I do my current work with enthusiasm"
lab var p_4303 "I enjoy my current work"
lab var p_4304 "I find my current work rewarding"
lab var p_4305 "I would like to continue my current work if circumstances permit"

rename p_4301 js1
rename p_4302 js2
rename p_4303 js3
rename p_4304 js4
rename p_4305 js5

egen js = rowmean(js1 js2 js3 js4 js5)
egen nonmissing_js = rownonmiss(js1 js2 js3 js4 js5)
replace js = . if nonmissing_js ~= 5
drop nonmissing_js

replace js =. if js1 ==.
replace js =. if js2 ==.
replace js =. if js3 ==.
replace js =. if js4 ==.
replace js =. if js5 ==.

lab var js "Job Satisfaction"

*******************************************************************

* Article 59 industry proxy. The year split approximates exposure using industry codes.

* Pre-2018 mapping: transport, sales, storage, finance, media, communications, research,
* education, advertising, health, sanitation, hospitality, cleaning, personal and social services.

gen byte art59 = ///
    (inlist(indcode_mid, 370, 450, 460, 470, 490, 500, 510, 550, 560, 590) | ///
     inlist(indcode_mid, 600, 640, 650, 660, 700, 850, 860) | ///
     inlist(indcode_9, 521, 529, 611, 612, 713, 714, 742, 871, 872, 961)) ///
    if year < 2018 & !missing(indcode_mid, indcode_9)

* From 2018: selected land transport, water and air transport, transport support and healthcare.
* The draft excludes 492 when approximating the passenger-route exception.
* This code measures industry coverage only. It does not measure rest periods or agreements.

gen byte art59_18 = ///
    (inlist(indcode_mid, 500, 510) | ///
     inlist(indcode_mid, 860) | ///
     inlist(indcode_10, 491, 493, 494, 495, 529)) ///
    if year >= 2018 & !missing(indcode_mid, indcode_10)

replace art59 = 1 if art59_18 == 1
replace art59 = 0 if art59_18 == 0

drop art59_18

label variable art59 "Article 59 industry eligibility (KSIC Rev. 9/10)"
tab year art59, missing

* The phased 40-hour and 52-hour rules are separate from this industry indicator.
* No separate implementation dates are assigned here.

save rev_cleaned_sample.dta, replace
