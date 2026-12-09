## Seeing if it works for other packages

library(medicaldata)

install.packages('pss', repos = c('https://racheloughton.r-universe.dev', 'https://cloud.r-project.org'))
library(pss)
library(tidyverse)


## Smartpill
# Can't tell if this is randomised or not

sp = smartpill
# sp$height_cat = "below 167"
# sp$height_cat[sp$Height >= 167] = "167 to 178"
# sp$height_cat[sp$Height >= 178] = "178 plus"
# sp$height_cat = as.factor(sp$height_cat)
#
# sp$Race2 = "One"
# sp$Race2[sp$Race >1] = "Two"
# sp$Race2[sp$Race > 2] = "Other"
# sp$Race2 = as.factor(sp$Race2)

### Use binning functions to do this

sp = quantile_bin(sp, c("Height", "Age"), 3)
sp = breaks_bin(sp, "Race", c(2, 3), c("One", "Two", "Other")) # Race is NA for alll Group == 0 so don't use!

sp |> group_by(Height_binned) |> summarise(min = min(Height), max = max(Height))
sp |> group_by(Race_binned) |> summarise(min = min(Race, na.rm=T), max = max(Race, na.rm=T))
sp |> group_by(Age_binned) |> summarise(min = min(Age, na.rm=T), max = max(Age, na.rm=T))

ps_sp = propscores(
  df = sp,
  cov_cols = c("Gender", "Height_binned", "Age_binned"),
  arm_col = "Group",
  intervention_level = 0,
  pz1_fn = pz1_expectedN(15)
)

ps_sp8 = propscores(
  df = sp,
  cov_cols = c("Gender", "Height_binned", "Age_binned"),
  arm_col = "Group",
  intervention_level = 0,
  cov_dist = "joint",
  pz1_fn = pz1_expectedN(8)
)

ps_sp80 = propscores(
  df = sp,
  cov_cols = c("Gender", "Height_binned", "Age_binned"),
  arm_col = "Group",
  intervention_level = 0,
  cov_dist = "joint",
  pz1_fn = pz1_expectedN(80)
)


ps_sp |> select("Gender", "Height_binned", "Age_binned", "count_int", "count_comp", "ratio", "PropScore")

ps_spm = propscores(
  df = sp,
  cov_cols = c("Gender", "Height_binned", "Age_binned"),
  arm_col = "Group",
  intervention_level = 0,
  cov_dist = "marginal",
  pz1_fn = pz1_expectedN(15)
)

ps_spm

## Candidates

cand_sp_j = candidates(
  df = sp,
  propscores = ps_sp80,
  seeds = 1:100,
  smd_order = 2,
  smd_cols = c("Gender", "Height_binned", "Age_binned"),
  sampling = "downsample"
)
plot_smd(cand_sp_j, smd_thresh = 0.1)

# scidesignR smoking data


library(scidesignR)
glimpse(nhefs9282)

nhef = nhefs9282 |> drop_na(smoke1982)
nhef = quantile_bin(nhef, "wt1982", 3)

nhef$wt82_bin = "Under 145"
nhef$wt82_bin[nhef$wt1982 > 145] = "145 to 175"
nhef$wt82_bin[nhef$wt1992 > 175] = "Over 175"
nhef$wt82_bin = as.factor(nhef$wt82_bin)

## Joint

ps_nhef_j = propscores(
  df = nhef,
  cov_cols = c("wt1982_binned", "sex", "genhealth1982", "cancer1982", "cough1982", "incomeclass"),
  arm_col = "smoke1982",
  intervention_level = 1,
  cov_dist = "joint",
  pz1_fn = pz1_expectedN(2000)
)


cand100_nhef_j = candidates(
  df = nhef,
  propscores = ps_nhef_j,
  seeds = 1:100,
  sampling = "repeat",
  smd_cols = c("wt1982_binned", "sex", "genhealth1982", "cancer1982", "cough1982", "incomeclass"),
  smd_order = 2
)

cand100_nhef_j_ddi = candidates(
  df = nhef,
  propscores = ps_nhef_j,
  seeds = 1:100,
  sampling = "downsample",
  drop_unmatched = T,
  smd_cols = c("wt82_bin", "sex", "genhealth1982", "cancer1982", "cough1982", "incomeclass"),
  smd_order = 2
)

## Choose seed 12

ms_nhef_j12_ndi = matched_sample(
  df = nhef,
  propscores = ps_nhef_j,
  seed = 12
)

ems_nhef_j12_ndi = expand_matched_df(ms_nhef_j12_ndi)



## UIS drug treatment study data

library(quantreg)

data(uis)

uis$age_bin = "Under 29"
uis$age_bin[uis$AGE>=29] = "29 to 35"
uis$age_bin[uis$AGE >= 35] = "35 plus"
uis$age_bin = as.factor(uis$age_bin)



ps_uis_j = propscores(
  df = uis,
  cov_cols = c("age_bin", )
)

## JIAS data

library(readxl)

jias = read_xlsx("working/JIAS_data.xlsx")

ps_jias_j = propscores(df = jias, cov_cols = c("gender", "agecat"), arm_col = "intervention", intervention_level = "Intervention", cov_dist = "joint", pz1_fn = pz1_estimate(0.5))

ps_jias_j |> select(c("gender", "agecat", "count_int", "count_comp", "PropScore"))


cand_jias_j100 = candidates(
  jias,
  ps_jias_j,
  seeds = 1:100,
  smd_cols = c("gender", "agecat"),
  smd_order = 2,
  sampling = "downsample",
  drop_unmatched = T
)

plot_smd(cand_jias_j100, smd_thresh = 0.1)

# marginal
ps_jias_m = propscores(df = jias, cov_cols = c("gender", "agecat"), arm_col = "intervention", intervention_level = "Intervention", cov_dist = "marginal", pz1_fn = pz1_estimate(0.5))

ps_jias_m |> select(c("gender", "agecat", "count_int", "count_comp", "PropScore"))


cand_jias_m100 = candidates(
  jias,
  ps_jias_m,
  seeds = 1:100,
  smd_cols = c("gender", "agecat"),
  smd_order = 2,
  sampling = "downsample",
  drop_unmatched = T
)

plot_smd(cand_jias_m100, smd_thresh = 0.1)

## CHecking paper supplement

### Propensity scores

ps_df = propscores(
  df = fm_data,
  cov_cols = c("nprev_sus_bin", "risk_ass", "category"),
  arm_col = "FM_equip",
  intervention_level = TRUE,
  pz1_fn = pz1_expectedN(314)
)


### Candidates for seeds 1:100

cand_100 = candidates(
  df = fm_data,
  propscores = ps_df,
  seeds = 1:100,
  smd_cols = c("category", "risk_ass", "nprev_sus_bin"),
  smd_order = 2,
  sampling = "downsample",
  drop_unmatched = T
)

plot_smd(cand_100, smd_thresh = 0.1)

### Working with seed = 7

match_7 = matched_sample(
  df = fm_data,
  propscores = ps_df,
  seed = 7,
  sampling = "downsample",
  drop_unmatched = T
)

## Usable data frame
emd_7 = expand_matched_df(match_7)

## Summary of dropped treated cases
dropped_cases(match_7)


