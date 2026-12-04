# Joint, estimate 0.15

    Code
      candidates(df = fm_data, propscores = eg_j_est015, seeds = 3 * (1:10),
      smd_cols = c("risk_ass", "category", "sus_age_bin"), smd_order = 2)
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
    Output
      # A tibble: 10 x 10
          seed n_int n_comp SMD_risk_ass SMD_category SMD_sus_age_bin
         <dbl> <int>  <int>        <dbl>        <dbl>           <dbl>
       1     3   314     94      0.0269        0.0762          0.0953
       2     6   314    102      0.00452       0.141           0.0614
       3     9   314    100      0.0357        0.0481          0.120 
       4    12   314     96      0.00990       0.0911          0.168 
       5    15   314     98      0.0230        0.130           0.251 
       6    18   314    101      0.0448        0.136           0.154 
       7    21   314    108      0.119         0.0830          0.144 
       8    24   314    104      0.0817        0.0390          0.0418
       9    27   314    100      0.0581        0.158           0.145 
      10    30   314    118      0.0560        0.117           0.149 
      # i 4 more variables: SMD_category.risk_ass <dbl>,
      #   SMD_risk_ass.sus_age_bin <dbl>, SMD_category.sus_age_bin <dbl>,
      #   max_SMD <dbl>

---

    Code
      candidates(df = fm_data, propscores = eg_j_est015, seeds = 3 * (1:10),
      smd_cols = c("risk_ass", "category", "sus_age_bin"), smd_order = 2, sampling = "downsample")
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
    Output
      # A tibble: 10 x 10
          seed n_int n_comp SMD_risk_ass SMD_category SMD_sus_age_bin
         <dbl> <int>  <int>        <dbl>        <dbl>           <dbl>
       1     3   313    104     0.0838         0.182           0.105 
       2     6   313    112     0.0141         0.109           0.131 
       3     9   313     89     0.0859         0.0912          0.201 
       4    12   313    106     0.0512         0.200           0.137 
       5    15   313    101     0.000208       0.0692          0.0879
       6    18   313    111     0.101          0.176           0.184 
       7    21   313     99     0.100          0.0522          0.130 
       8    24   313    117     0.0780         0.234           0.147 
       9    27   313     99     0.0541         0.118           0.126 
      10    30   313    112     0.0141         0.0644          0.163 
      # i 4 more variables: SMD_category.risk_ass <dbl>,
      #   SMD_risk_ass.sus_age_bin <dbl>, SMD_category.sus_age_bin <dbl>,
      #   max_SMD <dbl>

# Marginal, rescale to 1.25

    Code
      candidates(df = fm_data, propscores = eg_m_resc125, seeds = 3 * (1:10),
      smd_cols = c("risk_ass", "category", "sus_age_bin"), smd_order = 2)
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
    Output
      # A tibble: 10 x 10
          seed n_int n_comp SMD_risk_ass SMD_category SMD_sus_age_bin
         <dbl> <int>  <int>        <dbl>        <dbl>           <dbl>
       1     3   314    298      0.0241       0.0291           0.0379
       2     6   314    313      0.0120       0.0606           0.0844
       3     9   314    303      0.0716       0.0552           0.121 
       4    12   314    313      0.0332       0.0390           0.0609
       5    15   314    302      0.0328       0.0162           0.0650
       6    18   314    307      0.00764      0.0313           0.0426
       7    21   314    296      0.0245       0.0167           0.0969
       8    24   314    315      0.0256       0.0498           0.0881
       9    27   314    309      0.0385       0.0742           0.0829
      10    30   314    330      0.0736       0.00794          0.0600
      # i 4 more variables: SMD_category.risk_ass <dbl>,
      #   SMD_risk_ass.sus_age_bin <dbl>, SMD_category.sus_age_bin <dbl>,
      #   max_SMD <dbl>

---

    Code
      candidates(df = fm_data, propscores = eg_m_resc125, seeds = 3 * (1:10),
      smd_cols = c("risk_ass", "category", "sus_age_bin"), smd_order = 2, sampling = "downsample")
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
    Output
      # A tibble: 10 x 10
          seed n_int n_comp SMD_risk_ass SMD_category SMD_sus_age_bin
         <dbl> <int>  <int>        <dbl>        <dbl>           <dbl>
       1     3   296    286      0.00647       0.0276          0.0405
       2     6   289    281      0.0417        0.0194          0.0438
       3     9   293    296      0.0148        0.0249          0.0727
       4    12   290    279      0.0424        0.0304          0.0410
       5    15   289    275      0.0431        0.0303          0.0645
       6    18   295    279      0.0622        0.0559          0.0792
       7    21   289    271      0.0902        0.0344          0.0581
       8    24   294    285      0.00872       0.0600          0.0546
       9    27   289    290      0.0343        0.0257          0.0681
      10    30   288    293      0.0677        0.0495          0.0303
      # i 4 more variables: SMD_category.risk_ass <dbl>,
      #   SMD_risk_ass.sus_age_bin <dbl>, SMD_category.sus_age_bin <dbl>,
      #   max_SMD <dbl>

# semi-marginal, expectedN 300

    Code
      candidates(df = fm_data, propscores = eg_mix_exp300, seeds = 3 * (1:10),
      smd_cols = c("risk_ass", "category", "sus_age_bin", "suspect_age"), smd_order = 2)
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
      The interaction SMD will not include suspect_age as it does not have class factor or character
    Output
      # A tibble: 10 x 11
          seed n_int n_comp SMD_risk_ass SMD_category SMD_sus_age_bin SMD_suspect_age
         <dbl> <int>  <int>        <dbl>        <dbl>           <dbl>           <dbl>
       1     3   314    287      0.00767      0.0268           0.0392        0.0888  
       2     6   314    301      0.0304       0.0696           0.0924        0.108   
       3     9   314    294      0.0534       0.0581           0.107        -0.0627  
       4    12   314    311      0.0363       0.0372           0.0679        0.0608  
       5    15   314    289      0.0406       0.0111           0.0697       -0.0155  
       6    18   314    304      0.0141       0.0424           0.0329        0.0507  
       7    21   314    285      0.0274       0.00720          0.0956        0.0679  
       8    24   314    307      0.0359       0.0580           0.107         0.00895 
       9    27   314    298      0.0418       0.0930           0.0795        0.0193  
      10    30   314    313      0.0778       0.0390           0.0644        0.000527
      # i 4 more variables: SMD_category.risk_ass <dbl>,
      #   SMD_risk_ass.sus_age_bin <dbl>, SMD_category.sus_age_bin <dbl>,
      #   max_SMD <dbl>

---

    Code
      candidates(df = fm_data, propscores = eg_mix_exp300, seeds = 3 * (1:10),
      smd_cols = c("risk_ass", "category", "sus_age_bin", "suspect_age"), smd_order = 2,
      sampling = "downsample")
    Message
      There are 1 NA values in the category column. These rows will be lost.
      There are 1 NA values in the sus_age_bin column. These rows will be lost.
      The interaction SMD will not include suspect_age as it does not have class factor or character
    Output
      # A tibble: 10 x 11
          seed n_int n_comp SMD_risk_ass SMD_category SMD_sus_age_bin SMD_suspect_age
         <dbl> <int>  <int>        <dbl>        <dbl>           <dbl>           <dbl>
       1     3   302    280      0.00174       0.0369          0.0599         0.0204 
       2     6   293    277      0.0385        0.0155          0.0282         0.0674 
       3     9   298    291      0.0162        0.0216          0.0686         0.0662 
       4    12   294    274      0.0290        0.0342          0.0419         0.0483 
       5    15   295    271      0.0355        0.0361          0.0665         0.0126 
       6    18   299    277      0.0485        0.0501          0.0774         0.0252 
       7    21   294    267      0.0942        0.0404          0.0405         0.00343
       8    24   299    282      0.00546       0.0624          0.0521         0.0218 
       9    27   293    287      0.0438        0.0274          0.0674        -0.0212 
      10    30   290    285      0.0713        0.0522          0.0278         0.0547 
      # i 4 more variables: SMD_category.risk_ass <dbl>,
      #   SMD_risk_ass.sus_age_bin <dbl>, SMD_category.sus_age_bin <dbl>,
      #   max_SMD <dbl>

