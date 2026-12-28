#!/bin/bash
export TMPDIR=/mnt/hwdata/Users/wuxg/tmp/coverM
mamba run -n fastspar \
fastspar --otu_table /mnt/hwdata/Users/wuxg/LC_re/LC_qsub_sh/binning_sh/sa_099_sh/group_sparcc/Healthy_sparcc_sh/Healthy_abundant.txt \
--correlation /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Healthy_fastspar_output/correlation_covariance_pvalue/Healthy_median_correlation.tsv \
--covariance /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Healthy_fastspar_output/correlation_covariance_pvalue/Healthy_median_covariance.tsv \
--threads 40