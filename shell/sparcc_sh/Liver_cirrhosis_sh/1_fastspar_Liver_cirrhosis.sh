#!/bin/bash
export TMPDIR=/mnt/hwdata/Users/wuxg/tmp/coverM
mamba run -n fastspar \
fastspar --otu_table /mnt/hwdata/Users/wuxg/LC_re/LC_qsub_sh/binning_sh/sa_099_sh/group_sparcc/Liver_cirrhosis_sparcc_sh/Liver_cirrhosis_abundant.txt \
--correlation /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Liver_cirrhosis_fastspar_output/correlation_covariance_pvalue/Liver_cirrhosis_median_correlation.tsv \
--covariance /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Liver_cirrhosis_fastspar_output/correlation_covariance_pvalue/Liver_cirrhosis_median_covariance.tsv \
--threads 40