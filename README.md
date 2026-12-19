# Burnout from Overwork
## Job Disutility under Industrial Labor Shortage

**Joonghoe Kim** · Applied labor economics · South Korea, 2009–2023

**[Manuscript · 2025 MPP thesis (PDF)](Manuscript.pdf)** · [LaTeX](main.tex) · [References](reference.bib) · [Figures](figure/README.md) · [Tables](Tables.pdf) · [Analysis](Analysis/README.md) · [Panel construction](stata/)

The manuscript is the 2025 KDI School thesis. This public copy omits a duplicate title page, the signed approval page and a blank page. The text, results and original page numbering are preserved.

The [LaTeX source](main.tex) contains the thesis tables inline and loads [reference.bib](reference.bib) and ten files in [figure/](figure/). To typeset it, run `latexmk -pdf main.tex` from the repository root with a full TeX Live installation and Biber. The archived source retains its original front matter, so pagination can differ from the public PDF.

How do workers’ hours and job satisfaction vary with labor shortages in their industry? This repository builds a worker-year panel from the Korean Labor and Income Panel Study (KLIPS) and matches it to establishment-level survey aggregates (OLFSE).

**Status** — Research code for the journal revision. The current workflow ends at sample construction. The revised estimates and paper tables have yet to be reproduced. The repository includes aggregate thesis tables. Survey microdata and intermediate panels remain private.

### Analysis

[Econometric specifications and figure guide](Analysis/README.md) · [Run the thesis analysis](Analysis/run.do)

| Study component | Code |
|---|---|
| Sample summaries and group comparisons | [Descriptive statistics](Analysis/01_descriptives.do) |
| Labor shortages and working time | [Fixed effects and overtime participation](Analysis/02_hours.do) |
| Hours and job satisfaction | [Ordered logit and reduced-form diagnostics](Analysis/03_satisfaction.do) |
| Instrumental variables | [2SPS and first-stage diagnostics](Analysis/04_predictors.do) |
| Empirical figures | [Hours and CDF gaps](Analysis/05_figures.do) · [Trends, heatmap and clustering](Analysis/06_figures.R) |

### Thesis figures and tables

[Figure gallery](figure/README.md) · [Tables PDF](Tables.pdf) · [Table sources and CSV files](table_tex/README.md)

The original thesis used different satisfaction items and shortage measures. These exhibits document the earlier analysis.

| [Weekly hours and job satisfaction](figure/04-hours-satisfaction.png) | [Shortage rates by cluster](figure/06-cluster-trends-annotated.png) |
|---|---|
| ![Weekly hours and job satisfaction](figure/04-hours-satisfaction.png) | ![Shortage rates by cluster](figure/06-cluster-trends-annotated.png) |

### Original R scripts

- [Clustering and plots](R/plot_clustering_process.R) uses local thesis files `lbs.dta`, `lbs_average.dta`, `lbs_average_tot.dta` and `lbs_cluster.dta`.
- [Overtime participation](R/logistics_worktime_40.R) uses the original `final_data_lsr.dta`. Run these two scripts from a directory containing the corresponding inputs.
- [Table export](R/table_export.R) reads the 18 aggregate CSV files from `final_tables/`. See the [layout notes](table_tex/README.md) before rerunning it.

### Journal revision · Panel construction

| Stage | What it does | Check |
|---|---|---|
| [01 · Panel](stata/01_panel.do) | Reads worker and household panels and joins on household and year | Entry cohorts and panel length |
| [02 · Measures](stata/02_variables.do) | Constructs hours, earnings, worker outcomes and industry groupings | Unmapped divisions and Article 59 proxy by year |
| [03 · Shortages](stata/03_shortages.do) | Converts five half-year series into annual cell panels | Unique keys and row counts after reshape |
| [04 · Linkage](stata/04_linkage.do) | Links two shortage measures, restricts ages to 18–75 and applies complete-case filters | Unique worker-years, coverage and gaps |

### Run the build

Use a fresh Unicode-capable Stata session with the repository root as the working directory. The default build stages use built-in commands. Place authorized source files in the paths below. Keep original Korean source headers and values. Then run

```stata
do 00_master.do check
do 00_master.do
```

The first command checks file presence only. The second replaces generated files under `output/`, including `panel_build.log`, the linked sample before restrictions (`rev_linked_sample.dta`) and the final panel (`rev_final_sample.dta`). Keep this directory private. The run has not been tested against licensed inputs.

### Input inventory

- [KLIPS](https://www.kli.re.kr/klips/) — In `data/klips/`, place the two harmonized panels `individual_0827.dta` and `household_0827.dta`. Each must have one record per person-year or household-year, respectively. The analysis retains calendar years 2009–2023.
- [Ministry of Employment and Labor](https://laborstat.moel.go.kr/) — In `data/olfse/`, supply 15 UTF-8 CSV exports named `<series>_<period>.csv`. Use row 2 for column names, with region, industry and size (in either industry/size order) followed by half-year rates in descending order (H2 before H1). Use the source naming conventions at import.

| Series | Cell definition | Early periods |
|---|---|---|
| national_lsr | Section | 2009_2017 |
| national_size | Section × size | 2009_2017 |
| regional_lsr | Region × section | 2009_2017 |
| national_mid | Division × size | 2009_2012, 2013_2017 |
| regional_size | Region × section × size | 2009_2012, 2013_2017 |

All series except `national_size` also need 2018_2020 and 2021_2023. For example, the final regional size file is `regional_size_2021_2023.csv`.

### Alternative inputs

- To build the additional national section-by-size series for 2018–2023, supply `national_size_2018_2020.csv` and `national_size_2021_2023.csv` and run `do 00_master.do build full`. This adds outputs without changing either worker-level linkage.
- To [harmonize individual waves](stata/00_waves.do), use `do 00_master.do build standard waves` with 38 files named `klips09p.dta`, `klips09h.dta` through `klips27p.dta`, `klips27h.dta` in `data/klips/`. The earlier 2005 wave is outside the analysis window. Replace `build` with `check` to test input availability in any mode.
- Run each configuration in a clean output directory to avoid confusing previously generated auxiliary series with current output.

### Interpretation

- The annual rate is the arithmetic mean of the two half-year percentages. Missing either half leaves the year missing. The code uses KSIC Rev. 9 through 2017 and Rev. 10 thereafter.
- The final sample requires both `lsr_mid` (national division × size) and `lsr_regional` (regional section × size). The five-item satisfaction mean requires all five responses. The overtime indicator is one for more than 40 weekly hours.
- Hourly pay uses reported hours in its denominator. The Article 59 indicator approximates industry coverage. Neither construction by itself identifies a causal effect.

[Original thesis commands](archive/legacy_models.do) are preserved for comparison. Use [Analysis/run.do](Analysis/run.do) with the original thesis panel to run the models separately.
