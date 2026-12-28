#!/bin/bash
export TMPDIR=/mnt/hwdata/Users/wuxg/tmp
mamba run -n fastspar \
fastspar_pvalues --otu_table /mnt/hwdata/Users/wuxg/LC_re/LC_qsub_sh/binning_sh/sa_099_sh/group_sparcc/Liver_cirrhosis_sparcc_sh/Liver_cirrhosis_abundant.txt \
--correlation /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Liver_cirrhosis_fastspar_output/correlation_covariance_pvalue/Liver_cirrhosis_median_correlation.tsv \
--prefix /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Liver_cirrhosis_fastspar_output/bootstrap_correlation/cor_Liver_cirrhosis_ \
--permutations 1000 --outfile /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Liver_cirrhosis_fastspar_output/correlation_covariance_pvalue/Liver_cirrhosis_pvalues.tsv

