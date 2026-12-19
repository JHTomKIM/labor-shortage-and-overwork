# Analysis

[Manuscript](../Manuscript.pdf) · [Tables](../Tables.pdf) · [Figure gallery](../figure/README.md) · [Stata entry point](run.do)

This directory follows the 2025 thesis. The Stata estimates use the original worker panel, including its job satisfaction measure and cluster coding. The journal revision builds a different panel in [stata/](../stata/). Keep those inputs separate.

## Econometric specifications

| Thesis exhibit | Source | What is estimated |
|---|---|---|
| Tables 3–7 and A3 | [01 · Descriptives](01_descriptives.do) | Group means, dispersion, counts, job satisfaction domains and unequal-variance tests by overtime status |
| Tables 8–10, Eqs. 4.1–4.3 | [02 · Hours and overtime](02_hours.do) | Worker fixed effects with shortage rates, cluster indicators and cluster-specific slopes. Outcomes include weekly hours, hours per day, days worked and overtime participation. |
| Overtime sensitivity | [Stata conditional logit](02_hours.do) · [R fixed-effects logit](../R/logistics_worktime_40.R) | Alternative binary response models with different fixed-effect treatments |
| Table 11, Eqs. 4.4–4.5 | [03 · Job satisfaction](03_satisfaction.do) | Fixed-effects ordered logit with linear and quadratic hours and overtime interactions |
| Tables A4–A5 | [03 · Hours and days](03_satisfaction.do) | Daily hours and workdays enter separately, with and without overtime interactions |
| Table 12, Eq. 4.6 | [03 · Reduced form](03_satisfaction.do) | Cluster-specific shortage slopes under five sets of controls. These regressions cannot establish instrument exclusion. |
| Table 13, Eqs. 4.7–4.8 | [04 · Two-stage predictor substitution](04_predictors.do) | Separate projections for hours and squared hours, fitted-value diagnostics and two ordered-logit specifications |

The first stages use the original `predict, xb` convention. A fitted value for squared hours differs from the square of fitted hours. Second-stage standard errors follow the thesis commands and do not propagate first-stage uncertainty. Exports retain additional coefficients for inspection. The [typeset tables](../table_tex/README.md) use the original display inputs, including Tables 1, 2, A1 and A2.

## Figure sources

| Figure | Generation code | Archived output |
|---|---|---|
| 1–3 and 5 | Conceptual diagrams supplied as images | [Job demands](../figure/01-job-demands.png) · [Market](../figure/02-labor-market.png) · [Choice](../figure/03-overtime-choice.png) · [DAG](../figure/05-identification.png) |
| 4 | [Fractional polynomial fit with confidence band](05_figures.do) | [Weekly hours and satisfaction](../figure/04-hours-satisfaction.png) |
| 6 | [Cluster trends](06_figures.R) | [Plain](../figure/06-cluster-trends.png) · [Annotated](../figure/06-cluster-trends-annotated.png) |
| 7 | [Industry and size heatmap](06_figures.R) | [Heatmap](../figure/07-size-industry.png) |
| 8 | [Fitted-hour CDFs and normalized gaps](05_figures.do) | [Within-cluster gaps](../figure/08-cdf-gaps.png) |
| A1–A2 | [Industry trends and Ward.D2 clustering](06_figures.R) | [Trends](../figure/A1-industry-trends.png) · [Dendrogram](../figure/A2-dendrogram.png) |

Figure 8 compares the bottom and top shortage quartiles within each cluster. Additional outputs show normalized gaps and cluster 1 relative to clusters 2–4. The export uses 0.1-hour bins, removes missing fitted values and rates before ranking, and orders bins before accumulation. As in the [archived commands](../archive/legacy_models.do), differences are defined only at bins observed on both sides. These CDF diagnostics do not by themselves estimate a causal response.

## Running the analysis

From the repository root, use a fresh Stata 17+ session with `estout`, `ftools`, `reghdfe` and `feologit` installed. Place the original, already linked `final_data_lsr.dta` in `data/thesis/`. It must contain unique worker-years, the original industry and location fields, a shortage rate and the ordered cluster identifiers 1–4. Do not recode the clusters twice.

```stata
do Analysis/run.do check
do Analysis/run.do all
```

For a partial run, replace `all` with `summary`, `models` or `figures`. The figures mode runs the two first stages before drawing the Stata plots. The check mode loads the panel and checks its schema and command availability. If the grouped `region` variable or cohort flags are unavailable, their optional summaries are skipped. The original `address` field remains in the regressions.

For the R plots, place `lbs.dta`, `lbs_average.dta`, `lbs_cluster.dta` and `lbs_average_tot.dta` in `data/thesis/`. Use R with ggplot2, haven, tidyverse, cluster and factoextra.

```sh
Rscript Analysis/06_figures.R
```

The [original R plotting script](../R/plot_clustering_process.R) is retained. The export version also writes cluster assignments. For the separate R logit, run `source("../../R/logistics_worktime_40.R")` from `data/thesis/` with fixest installed.

New output goes to `output/thesis/`. Repeated runs replace generated files there. Keep logs, intermediate files and survey data private. The code has been checked against the original commands. Numerical replication in Stata and R remains pending.
