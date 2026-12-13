# 7COM1079 Group 63: Hospital Admission Refusals

## Research question
Is there a difference between the proportion of admission requests refused by the emergency service and by the surgery service?

## Dataset
DS357, Hospital Beds Management (synthetic data):
https://www.kaggle.com/datasets/jaderz/hospital-beds-management

The analysis uses `services_weekly.csv` (208 rows, 10 columns).

## Project structure
- `analysis.R`: data checks, statistical tests and graphs
- `data/services_weekly.csv`: input data
- `figures/`: output graphs

## How to run
Install the packages once, in R:

```r
install.packages(c("readr", "dplyr", "tidyr", "ggplot2"))
```

Then run from the project folder:

```bash
Rscript analysis.R
```

## Results
| Service | Requests refused |
|---|---|
| Emergency | 80.9% |
| Surgery | 24.8% |

The difference is statistically significant (two-proportion test, p < 0.001).

## Team members
- Khaja Vali Sheik
- Naresh Dharavath
- Nagalakshmi Duddela
- Pavani Chowdary Sadineni
- Umesh Yangala
