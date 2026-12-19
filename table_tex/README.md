# Thesis tables

[Read all 18 tables in one PDF](../Tables.pdf) · [R export script](../R/table_export.R)

The archived tables use the original sample and variable definitions. The journal revision changes the satisfaction items and shortage measures. The two sets of results should be interpreted separately.

| Table | LaTeX source | Display data |
|---|---|---|
| 1 | [History of Working Hours Regulations in Korea](Table1.tex) | [CSV](../final_tables/History%20of%20working%20hour%20regulations.csv) |
| 2 | [List of Industries with KSIC](Table2.tex) | [CSV](../final_tables/KSIC.csv) |
| 3 | [Summary Statistics of Demographic Characteristics](Table3.tex) | [CSV](../final_tables/su_demo1.csv) |
| 4 | [Summary Statistics of Labor Characteristics](Table4.tex) | [CSV](../final_tables/su_work1.csv) |
| 5 | [Descriptive Statistics of Working Schedules](Table5.tex) | [CSV](../final_tables/working%20hour%20distribution.csv) |
| 6 | [Descriptive Statistics of Working Environment](Table6.tex) | [CSV](../final_tables/su_desc1.csv) |
| 7 | [Overtime Worker and Working Hour Distribution by Cluster](Table7.tex) | [CSV](../final_tables/cluster_work.csv) |
| 8 | [Effects of Industrial Labor Shortage on Working Hour Decisions (Equation 4.1)](Table8.tex) | [CSV](../final_tables/est00.csv) |
| 9 | [Effects of Labor Shortage Cluster Group on Working Hour Decisions (Equation 4.2)](Table9.tex) | [CSV](../final_tables/est_cl.csv) |
| 10 | [Effects of Labor Shortage Cluster Group on Working Hour Decisions (Equation 4.3)](Table10.tex) | [CSV](../final_tables/est_cl_00.csv) |
| 11 | [Relationship between Weekly Working Hours and Job Satisfaction (Equation 4.4 and 4.5)](Table11.tex) | [CSV](../final_tables/est0.csv) |
| 12 | [Preliminary Test on Exclusion Restriction (Equation 4.6)](Table12.tex) | [CSV](../final_tables/est5.csv) |
| 13 | [2SPS-IV Estimates of Overtime Effects on Job Satisfaction (Equation 4.7 and 4.8)](Table13.tex) | [CSV](../final_tables/iv_result.csv) |
| A1 | [Definition of Variables (KLIPS)](TableA1.tex) | [CSV](../final_tables/variable.csv) |
| A2 | [Descriptive Statistics of Labor Shortage Rate](TableA2.tex) | [CSV](../final_tables/su_desc2.csv) |
| A3 | [Summary Statistics on Each Domain of Job Satisfaction](TableA3.tex) | [CSV](../final_tables/summary_js.csv) |
| A4 | [Decomposition of Working Hours into Daily Hours and Workdays (Equation 4.4a)](TableA4.tex) | [CSV](../final_tables/est3.csv) |
| A5 | [Decomposition of Working Hours into Daily Hours and Workdays (Equation 4.5a)](TableA5.tex) | [CSV](../final_tables/est2.csv) |

The PDF keeps estimates and their standard errors together. Table A2 shows the same 16 industry codes in two blocks. The LaTeX fragments omit automatic row gaps and negative vertical skips. They require a parent document with booktabs, graphicx, array, longtable, threeparttable, threeparttablex, pdflscape and xcolor with the table option.

Running the original R exporter from the repository root regenerates the original kableExtra spacing and replaces these fragments. Use a separate working copy to preserve the edited layout.
