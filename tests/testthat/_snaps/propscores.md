# Joint, rescale to 1.5

    Code
      ps_test1
    Output
         risk_ass          category sus_age_bin prop_treated   prop_comp      ratio
      1    MEDIUM Course of conduct    Under 29  0.035031847 0.092240117 0.37978971
      2      HIGH Course of conduct    Under 29  0.111464968 0.042459736 2.62519218
      3    MEDIUM        Theft / CD    Under 29  0.000000000 0.013177160 0.00000000
      4      HIGH        Theft / CD    Under 29  0.009554140 0.004392387 2.17515924
      5    MEDIUM    Violent/Sexual    Under 29  0.012738854 0.064421669 0.19774175
      6      HIGH    Violent/Sexual    Under 29  0.076433121 0.027818448 2.74756956
      7    MEDIUM Course of conduct       29-32  0.054140127 0.055636896 0.97309755
      8      HIGH Course of conduct       29-32  0.047770701 0.027818448 1.71723098
      9    MEDIUM        Theft / CD       29-32  0.000000000 0.013177160 0.00000000
      10     HIGH        Theft / CD       29-32  0.006369427 0.002928258 2.17515924
      11   MEDIUM    Violent/Sexual       29-32  0.022292994 0.029282577 0.76130573
      12     HIGH    Violent/Sexual       29-32  0.066878981 0.026354319 2.53768577
      13   MEDIUM Course of conduct       33-39  0.066878981 0.095168375 0.70274375
      14     HIGH Course of conduct       33-39  0.127388535 0.052708638 2.41684360
      15   MEDIUM        Theft / CD       33-39  0.000000000 0.014641288 0.00000000
      16     HIGH        Theft / CD       33-39  0.003184713 0.007320644 0.43503185
      17   MEDIUM    Violent/Sexual       33-39  0.019108280 0.058565154 0.32627389
      18     HIGH    Violent/Sexual       33-39  0.076433121 0.036603221 2.08815287
      19   MEDIUM Course of conduct         40+  0.076433121 0.124450952 0.61416261
      20     HIGH Course of conduct         40+  0.092356688 0.035139092 2.62831741
      21   MEDIUM        Theft / CD         40+  0.003184713 0.020497804 0.15536852
      22     HIGH        Theft / CD         40+  0.003184713 0.000000000        Inf
      23   MEDIUM    Violent/Sexual         40+  0.006369427 0.103953148 0.06127209
      24     HIGH    Violent/Sexual         40+  0.082802548 0.051244510 1.61583258
         count_comp count_treated  PropScore
      1          63            11 0.13822751
      2          29            35 0.95545977
      3           9             0 0.00000000
      4           3             3 0.79166667
      5          44             4 0.07196970
      6          19            24 1.00000000
      7          38            17 0.35416667
      8          19            15 0.62500000
      9           9             0 0.00000000
      10          2             2 0.79166667
      11         20             7 0.27708333
      12         18            21 0.92361111
      13         65            21 0.25576923
      14         36            40 0.87962963
      15         10             0 0.00000000
      16          5             1 0.15833333
      17         40             6 0.11875000
      18         25            24 0.76000000
      19         85            24 0.22352941
      20         24            29 0.95659722
      21         14             1 0.05654762
      22          0             1        Inf
      23         71             2 0.02230047
      24         35            26 0.58809524

# More covs (some 00), FM_equip

    Code
      propscores(df = fm_data, cov_cols = c("risk_ass", "category", "sus_age_bin",
        "nprev_sus_bin"), arm_col = "FM_equip", treated_level = TRUE, pz1_fn = pz1_expectedN(
        300))
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
      p(z=1) has been set to 0.496118
    Output
         risk_ass          category sus_age_bin nprev_sus_bin prop_treated
      1    MEDIUM Course of conduct    Under 29          zero  0.028662420
      2      HIGH Course of conduct    Under 29          zero  0.028662420
      3    MEDIUM        Theft / CD    Under 29          zero  0.000000000
      4      HIGH        Theft / CD    Under 29          zero  0.006369427
      5    MEDIUM    Violent/Sexual    Under 29          zero  0.006369427
      6      HIGH    Violent/Sexual    Under 29          zero  0.047770701
      7    MEDIUM Course of conduct       29-32          zero  0.025477707
      8      HIGH Course of conduct       29-32          zero  0.025477707
      9    MEDIUM        Theft / CD       29-32          zero  0.000000000
      10     HIGH        Theft / CD       29-32          zero  0.000000000
      11   MEDIUM    Violent/Sexual       29-32          zero  0.012738854
      12     HIGH    Violent/Sexual       29-32          zero  0.031847134
      13   MEDIUM Course of conduct       33-39          zero  0.022292994
      14     HIGH Course of conduct       33-39          zero  0.035031847
      15   MEDIUM        Theft / CD       33-39          zero  0.000000000
      16     HIGH        Theft / CD       33-39          zero  0.000000000
      17   MEDIUM    Violent/Sexual       33-39          zero  0.012738854
      18     HIGH    Violent/Sexual       33-39          zero  0.006369427
      19   MEDIUM Course of conduct         40+          zero  0.028662420
      20     HIGH Course of conduct         40+          zero  0.035031847
      21   MEDIUM        Theft / CD         40+          zero  0.000000000
      22     HIGH        Theft / CD         40+          zero  0.003184713
      23   MEDIUM    Violent/Sexual         40+          zero  0.003184713
      24     HIGH    Violent/Sexual         40+          zero  0.038216561
      25   MEDIUM Course of conduct    Under 29           one  0.003184713
      26     HIGH Course of conduct    Under 29           one  0.038216561
      27   MEDIUM        Theft / CD    Under 29           one  0.000000000
      28     HIGH        Theft / CD    Under 29           one  0.000000000
      29   MEDIUM    Violent/Sexual    Under 29           one  0.003184713
      30     HIGH    Violent/Sexual    Under 29           one  0.015923567
      31   MEDIUM Course of conduct       29-32           one  0.006369427
      32     HIGH Course of conduct       29-32           one  0.006369427
      33   MEDIUM        Theft / CD       29-32           one  0.000000000
      34     HIGH        Theft / CD       29-32           one  0.000000000
      35   MEDIUM    Violent/Sexual       29-32           one  0.006369427
      36     HIGH    Violent/Sexual       29-32           one  0.006369427
      37   MEDIUM Course of conduct       33-39           one  0.022292994
      38     HIGH Course of conduct       33-39           one  0.035031847
      39   MEDIUM        Theft / CD       33-39           one  0.000000000
      40     HIGH        Theft / CD       33-39           one  0.000000000
      41   MEDIUM    Violent/Sexual       33-39           one  0.000000000
      42     HIGH    Violent/Sexual       33-39           one  0.022292994
      43   MEDIUM Course of conduct         40+           one  0.022292994
      44     HIGH Course of conduct         40+           one  0.025477707
      45   MEDIUM        Theft / CD         40+           one  0.000000000
      46     HIGH        Theft / CD         40+           one  0.000000000
      47   MEDIUM    Violent/Sexual         40+           one  0.003184713
      48     HIGH    Violent/Sexual         40+           one  0.006369427
      49   MEDIUM Course of conduct    Under 29        2 plus  0.003184713
      50     HIGH Course of conduct    Under 29        2 plus  0.044585987
      51   MEDIUM        Theft / CD    Under 29        2 plus  0.000000000
      52     HIGH        Theft / CD    Under 29        2 plus  0.003184713
      53   MEDIUM    Violent/Sexual    Under 29        2 plus  0.003184713
      54     HIGH    Violent/Sexual    Under 29        2 plus  0.012738854
      55   MEDIUM Course of conduct       29-32        2 plus  0.022292994
      56     HIGH Course of conduct       29-32        2 plus  0.015923567
      57   MEDIUM        Theft / CD       29-32        2 plus  0.000000000
      58     HIGH        Theft / CD       29-32        2 plus  0.006369427
      59   MEDIUM    Violent/Sexual       29-32        2 plus  0.003184713
      60     HIGH    Violent/Sexual       29-32        2 plus  0.028662420
      61   MEDIUM Course of conduct       33-39        2 plus  0.022292994
      62     HIGH Course of conduct       33-39        2 plus  0.057324841
      63   MEDIUM        Theft / CD       33-39        2 plus  0.000000000
      64     HIGH        Theft / CD       33-39        2 plus  0.003184713
      65   MEDIUM    Violent/Sexual       33-39        2 plus  0.006369427
      66     HIGH    Violent/Sexual       33-39        2 plus  0.047770701
      67   MEDIUM Course of conduct         40+        2 plus  0.025477707
      68     HIGH Course of conduct         40+        2 plus  0.031847134
      69   MEDIUM        Theft / CD         40+        2 plus  0.003184713
      70     HIGH        Theft / CD         40+        2 plus  0.000000000
      71   MEDIUM    Violent/Sexual         40+        2 plus  0.000000000
      72     HIGH    Violent/Sexual         40+        2 plus  0.038216561
           prop_comp       ratio count_comp count_treated   PropScore
      1  0.004392387  6.52547771          3             9  3.23741007
      2  0.001464129 19.57643312          1             9  9.71223022
      3  0.000000000  0.00000000          0             0  0.00000000
      4  0.000000000         Inf          0             2         Inf
      5  0.000000000         Inf          0             2         Inf
      6  0.000000000         Inf          0            15         Inf
      7  0.002928258  8.70063694          2             8  4.31654676
      8  0.001464129 17.40127389          1             8  8.63309353
      9  0.000000000  0.00000000          0             0  0.00000000
      10 0.000000000  0.00000000          0             0  0.00000000
      11 0.001464129  8.70063694          1             4  4.31654676
      12 0.000000000         Inf          0            10         Inf
      13 0.002928258  7.61305732          2             7  3.77697842
      14 0.002928258 11.96337580          2            11  5.93525180
      15 0.000000000  0.00000000          0             0  0.00000000
      16 0.000000000  0.00000000          0             0  0.00000000
      17 0.000000000         Inf          0             4         Inf
      18 0.000000000         Inf          0             2         Inf
      19 0.014641288  1.95764331         10             9  0.97122302
      20 0.005856515  5.98168790          4            11  2.96762590
      21 0.001464129  0.00000000          1             0  0.00000000
      22 0.000000000         Inf          0             1         Inf
      23 0.007320644  0.43503185          5             1  0.21582734
      24 0.001464129 26.10191083          1            12 12.94964029
      25 0.029282577  0.10875796         20             1  0.05395683
      26 0.014641288  2.61019108         10            12  1.29496403
      27 0.007320644  0.00000000          5             0  0.00000000
      28 0.001464129  0.00000000          1             0  0.00000000
      29 0.032210835  0.09887087         22             1  0.04905167
      30 0.008784773  1.81263270          6             5  0.89928058
      31 0.024890190  0.25590109         17             2  0.12695726
      32 0.001464129  4.35031847          1             2  2.15827338
      33 0.004392387  0.00000000          3             0  0.00000000
      34 0.000000000  0.00000000          0             0  0.00000000
      35 0.010248902  0.62147407          7             2  0.30832477
      36 0.005856515  1.08757962          4             2  0.53956835
      37 0.016105417  1.38419224         11             7  0.68672335
      38 0.005856515  5.98168790          4            11  2.96762590
      39 0.001464129  0.00000000          1             0  0.00000000
      40 0.000000000  0.00000000          0             0  0.00000000
      41 0.029282577  0.00000000         20             0  0.00000000
      42 0.007320644  3.04522293          5             7  1.51079137
      43 0.026354319  0.84589526         18             7  0.41966427
      44 0.004392387  5.80042463          3             8  2.87769784
      45 0.004392387  0.00000000          3             0  0.00000000
      46 0.000000000  0.00000000          0             0  0.00000000
      47 0.039531479  0.08056145         27             1  0.03996803
      48 0.011713031  0.54378981          8             2  0.26978417
      49 0.058565154  0.05437898         40             1  0.02697842
      50 0.026354319  1.69179052         18            14  0.83932854
      51 0.005856515  0.00000000          4             0  0.00000000
      52 0.002928258  1.08757962          2             1  0.53956835
      53 0.032210835  0.09887087         22             1  0.04905167
      54 0.019033675  0.66927976         13             4  0.33204206
      55 0.027818448  0.80137446         19             7  0.39757668
      56 0.024890190  0.63975272         17             5  0.31739314
      57 0.008784773  0.00000000          6             0  0.00000000
      58 0.002928258  2.17515924          2             2  1.07913669
      59 0.017569546  0.18126327         12             1  0.08992806
      60 0.020497804  1.39831665         14             9  0.69373073
      61 0.076134700  0.29280990         52             7  0.14526840
      62 0.043923865  1.30509554         30            18  0.64748201
      63 0.013177160  0.00000000          9             0  0.00000000
      64 0.007320644  0.43503185          5             1  0.21582734
      65 0.029282577  0.21751592         20             2  0.10791367
      66 0.029282577  1.63136943         20            15  0.80935252
      67 0.083455344  0.30528551         57             8  0.15145778
      68 0.024890190  1.27950543         17            10  0.63478629
      69 0.014641288  0.21751592         10             1  0.10791367
      70 0.000000000  0.00000000          0             0  0.00000000
      71 0.057101025  0.00000000         39             0  0.00000000
      72 0.038067350  1.00391965         26            12  0.49806309

# Char, Joint, rescale to 1.5

    Code
      propscores(df = fm_data_char, cov_cols = c("risk_ass", "category",
        "sus_age_bin"), arm_col = "FM_equip", treated_level = TRUE, pz1_fn = pz1_rescale(
        1))
    Message
      Column risk_ass has been coerced to a factor with 2 levels
      There are 1 NA values in the category column. These rows will be lost.
      Column category has been coerced to a factor with 3 levels
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
      p(z=1) has been set to 0.363958
    Output
         risk_ass          category sus_age_bin prop_treated   prop_comp      ratio
      1      HIGH Course of conduct    Under 29  0.111464968 0.042459736 2.62519218
      2    MEDIUM Course of conduct    Under 29  0.035031847 0.092240117 0.37978971
      3      HIGH        Theft / CD    Under 29  0.009554140 0.004392387 2.17515924
      4    MEDIUM        Theft / CD    Under 29  0.000000000 0.013177160 0.00000000
      5      HIGH    Violent/Sexual    Under 29  0.076433121 0.027818448 2.74756956
      6    MEDIUM    Violent/Sexual    Under 29  0.012738854 0.064421669 0.19774175
      7      HIGH Course of conduct       29-32  0.047770701 0.027818448 1.71723098
      8    MEDIUM Course of conduct       29-32  0.054140127 0.055636896 0.97309755
      9      HIGH        Theft / CD       29-32  0.006369427 0.002928258 2.17515924
      10   MEDIUM        Theft / CD       29-32  0.000000000 0.013177160 0.00000000
      11     HIGH    Violent/Sexual       29-32  0.066878981 0.026354319 2.53768577
      12   MEDIUM    Violent/Sexual       29-32  0.022292994 0.029282577 0.76130573
      13     HIGH Course of conduct       33-39  0.127388535 0.052708638 2.41684360
      14   MEDIUM Course of conduct       33-39  0.066878981 0.095168375 0.70274375
      15     HIGH        Theft / CD       33-39  0.003184713 0.007320644 0.43503185
      16   MEDIUM        Theft / CD       33-39  0.000000000 0.014641288 0.00000000
      17     HIGH    Violent/Sexual       33-39  0.076433121 0.036603221 2.08815287
      18   MEDIUM    Violent/Sexual       33-39  0.019108280 0.058565154 0.32627389
      19     HIGH Course of conduct         40+  0.092356688 0.035139092 2.62831741
      20   MEDIUM Course of conduct         40+  0.076433121 0.124450952 0.61416261
      21     HIGH        Theft / CD         40+  0.003184713 0.000000000        Inf
      22   MEDIUM        Theft / CD         40+  0.003184713 0.020497804 0.15536852
      23     HIGH    Violent/Sexual         40+  0.082802548 0.051244510 1.61583258
      24   MEDIUM    Violent/Sexual         40+  0.006369427 0.103953148 0.06127209
         count_comp count_treated  PropScore
      1          29            35 0.95545977
      2          63            11 0.13822751
      3           3             3 0.79166667
      4           9             0 0.00000000
      5          19            24 1.00000000
      6          44             4 0.07196970
      7          19            15 0.62500000
      8          38            17 0.35416667
      9           2             2 0.79166667
      10          9             0 0.00000000
      11         18            21 0.92361111
      12         20             7 0.27708333
      13         36            40 0.87962963
      14         65            21 0.25576923
      15          5             1 0.15833333
      16         10             0 0.00000000
      17         25            24 0.76000000
      18         40             6 0.11875000
      19         24            29 0.95659722
      20         85            24 0.22352941
      21          0             1        Inf
      22         14             1 0.05654762
      23         35            26 0.58809524
      24         71             2 0.02230047

# Char, List, expected N of 300 WILL HAVE CHANGED

    Code
      propscores(df = fm_data_char, cov_cols = c("risk_ass", "category",
        "sus_age_bin"), arm_col = "FM_equip", treated_level = TRUE, pz1_fn = pz1_expectedN(
        300))
    Message
      Column risk_ass has been coerced to a factor with 2 levels
      There are 1 NA values in the category column. These rows will be lost.
      Column category has been coerced to a factor with 3 levels
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
      p(z=1) has been set to 0.440642
    Output
         risk_ass          category sus_age_bin prop_treated   prop_comp      ratio
      1      HIGH Course of conduct    Under 29  0.111464968 0.042459736 2.62519218
      2    MEDIUM Course of conduct    Under 29  0.035031847 0.092240117 0.37978971
      3      HIGH        Theft / CD    Under 29  0.009554140 0.004392387 2.17515924
      4    MEDIUM        Theft / CD    Under 29  0.000000000 0.013177160 0.00000000
      5      HIGH    Violent/Sexual    Under 29  0.076433121 0.027818448 2.74756956
      6    MEDIUM    Violent/Sexual    Under 29  0.012738854 0.064421669 0.19774175
      7      HIGH Course of conduct       29-32  0.047770701 0.027818448 1.71723098
      8    MEDIUM Course of conduct       29-32  0.054140127 0.055636896 0.97309755
      9      HIGH        Theft / CD       29-32  0.006369427 0.002928258 2.17515924
      10   MEDIUM        Theft / CD       29-32  0.000000000 0.013177160 0.00000000
      11     HIGH    Violent/Sexual       29-32  0.066878981 0.026354319 2.53768577
      12   MEDIUM    Violent/Sexual       29-32  0.022292994 0.029282577 0.76130573
      13     HIGH Course of conduct       33-39  0.127388535 0.052708638 2.41684360
      14   MEDIUM Course of conduct       33-39  0.066878981 0.095168375 0.70274375
      15     HIGH        Theft / CD       33-39  0.003184713 0.007320644 0.43503185
      16   MEDIUM        Theft / CD       33-39  0.000000000 0.014641288 0.00000000
      17     HIGH    Violent/Sexual       33-39  0.076433121 0.036603221 2.08815287
      18   MEDIUM    Violent/Sexual       33-39  0.019108280 0.058565154 0.32627389
      19     HIGH Course of conduct         40+  0.092356688 0.035139092 2.62831741
      20   MEDIUM Course of conduct         40+  0.076433121 0.124450952 0.61416261
      21     HIGH        Theft / CD         40+  0.003184713 0.000000000        Inf
      22   MEDIUM        Theft / CD         40+  0.003184713 0.020497804 0.15536852
      23     HIGH    Violent/Sexual         40+  0.082802548 0.051244510 1.61583258
      24   MEDIUM    Violent/Sexual         40+  0.006369427 0.103953148 0.06127209
         count_comp count_treated  PropScore
      1          29            35 1.15676986
      2          63            11 0.16735129
      3           3             3 0.95846645
      4           9             0 0.00000000
      5          19            24 1.21069447
      6          44             4 0.08713331
      7          19            15 0.75668404
      8          38            17 0.42878762
      9           2             2 0.95846645
      10          9             0 0.00000000
      11         18            21 1.11821086
      12         20             7 0.33546326
      13         36            40 1.06496273
      14         65            21 0.30965839
      15          5             1 0.19169329
      16         10             0 0.00000000
      17         25            24 0.92012780
      18         40             6 0.14376997
      19         24            29 1.15814696
      20         85            24 0.27062582
      21          0             1        Inf
      22         14             1 0.06846189
      23         35            26 0.71200365
      24         71             2 0.02699906

