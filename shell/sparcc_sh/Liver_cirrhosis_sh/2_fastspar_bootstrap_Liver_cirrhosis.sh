#!/bin/bash
export TMPDIR=/mnt/hwdata/Users/wuxg/tmp
mamba run -n fastspar \
fastspar_bootstrap --otu_table /mnt/hwdata/Users/wuxg/LC_re/LC_qsub_sh/binning_sh/sa_099_sh/group_sparcc/Liver_cirrhosis_sparcc_sh/Liver_cirrhosis_abundant.txt \
--number 1000 \
--prefix /mnt/hwdata/Users/wuxg/LC_re/binning/sa_099/group_sparcc/Liver_cirrhosis_fastspar_output/bootstrap_counts/Liver_cirrhosis

