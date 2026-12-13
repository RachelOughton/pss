# pss
Performs propensity score sampling to generate a matched comparison group in a quasi-experimental study where an 'external' comparison cohort is being used. By 'external', we mean a cohort for which the intervention is not available to anyone (for example, a different time or region from the treatment group) (Oughton et. al. 2026) <https://doi.org/10.21203/rs.3.rs-11987712/v1>. The method requires data for the treated group (those who received the intervention) and an external comparison cohort.

For an explanation of how to use this package, including the standard workflow and some examples, please see the vignette.

## Installation

You can install the released version of `pss` from CRAN with:

```r
install.packages("pss")
```

Alternatively, you can install the development version from r-universe:

```r
install.packages('pss', repos = c('https://racheloughton.r-universe.dev', 'https://cloud.r-project.org'))
```
