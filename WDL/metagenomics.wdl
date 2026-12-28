import "./structure.wdl"
import "./fastq_filter_qc.wdl" as data_prepare


workflow xtao_base_metagenomics{
    Array[Sample] raw_samples 
    Host host
    Int assemble_thread 
    Float assemble_memory

    ### temp for test ### 
    #Array[Sample] clean_samples = raw_samples

    ### this is right ####

    scatter(sample in raw_samples) {
    	call data_prepare.sample_fastq_cleanup {input : raw_sample= sample , host = host}
    } 

    Array[Sample] clean_samples = sample_fastq_cleanup.clean_data 

    scatter( s in clean_samples){
	call fifo as fifo_r1 {input: fin = s.fastq1}
        call fifo as fifo_r2 {input: fin = s.fastq2}
    }
    Array[File] r1s = fifo_r1.fout
    Array[File] r2s = fifo_r2.fout

    call assemble{ 
	input : 
        	r1_reads = r1s, 
		r2_reads = r2s,
	        assemble_thread = assemble_thread ,
		assemble_memory = assemble_memory 
    }
    call seqkit_filter_len { input : fasta = assemble.assemble_result_fa }

    call gene_predict{ input : 
		genome_fasta  = seqkit_filter_len.filter_len_fa,
		prefix = "prokka_genes" }

    call index_genes{ input : 
               protein_fa = gene_predict.cds_fa
    }   

    scatter(ready_sample in clean_samples) {
        call quant_genes{ 
            input: 
                r1 = ready_sample.fastq1 ,
                r2 = ready_sample.fastq2 ,
                salmon_index = index_genes.salmon_index, 
                prefix = ready_sample.prefix
        }
        call bbmap { input : 
                assemble_fasta = seqkit_filter_len.filter_len_fa, 
                prefix = ready_sample.prefix,
                r1 = ready_sample.fastq1  , 
                r2 = ready_sample.fastq2
        }
        call sort_bam{ 
            input: 
                sam = bbmap.sam, 
                prefix = ready_sample.prefix
        }
    }


    call binning{ 
        input : 
            assemble_fasta = seqkit_filter_len.filter_len_fa , 
            sample_bams =  sort_bam.sorted_bam 
    }
}

task fifo{
	File fin
        command{
		echo done
	}
	runtime{
		docker : "library/fastp:0.24.0"	
	}
	output{
		File fout = "${fin}"
	}
}



task assemble{
    Array[File] r1_reads 
    Array[File] r2_reads 
    
    Int assemble_thread 
    Float assemble_memory

    command{
        megahit -1 ${sep="," r1_reads} -2 ${sep="," r2_reads}  --num-cpu-threads ${assemble_thread} -o megahit_assemble_result 
    }
    output{
        File assemble_result_fa = "megahit_assemble_result/final.contigs.fa"
    }
    runtime{
        docker:"library/megahit:v1.2.9";
        cpu:"${assemble_thread}";
	memory : "${assemble_memory}G"
    }
}

task gene_predict{
    File genome_fasta
    String prefix 
    command{
        prokka --outdir prokka-results --prefix ${prefix} ${genome_fasta}  --metagenome
    } 
    output{
        File protein_fa = "prokka-results/${prefix}.faa"
        File cds_fa = "prokka-results/${prefix}.ffn"
    }
    runtime{
        docker:"library/prokka:1.14.6";
	cpu:"8" ;
	memory:"80G"
    }
}

#task bbmap_index {}

task bbmap{
    File assemble_fasta
    File r1
    File r2
    String prefix
    command{
        /bbmap/bbmap.sh in1=${r1} in2=${r2}  out=${prefix}.sam ref=${assemble_fasta} nodisk
    }
    output{
        File sam="${prefix}.sam"
    }
    runtime{
        docker:"library/bbmap:38.90"
        cpu:"4"
        memory:"20G"
    }
}

task sort_bam{
    File sam
    String prefix
    command{
        samtools view -b --thread 20 ${sam} -o ${prefix}.bam
        samtools sort --threads 20 ${prefix}.bam  -o ${prefix}.sorted.bam
    }
    output{
        File sorted_bam = "${prefix}.sorted.bam"
    }
    runtime{
        docker:"library/bwa:0.7.16a"
        cpu:"8"
        memory:"20G"
    }
}

task binning {
    Array[File] sample_bams 
    File assemble_fasta
 
    command{
        runMetaBat.sh ${assemble_fasta} ${sep=" " sample_bams}

    }
    runtime{
        docker : "library/metawrap:1.2";
        cpu : "20";
	memory:"80G"
    }

}

task index_genes{
    File protein_fa 
    command{
        salmon index -t ${protein_fa} -i transcripts_index
    }
    output{
        File salmon_index="transcripts_index"
    }
    runtime{
        docker:"library/metawrap:1.2";
        cpu : 2 ; 
	memory : "20G"
    }
}

task quant_genes {
    File r1
    File r2 
    File salmon_index 
    String prefix 
    command{
        salmon quant -l A -1 ${r1} -2 ${r2} -i ${salmon_index} -o ${prefix}.salmon.count -p 20  >${prefix}.salmon.log 2>&1
    }
    output{
        File salmon_quant_dir="${prefix}.salmon.count"
        File salmon_sf="${prefix}.salmon.count/"
    }
    runtime{
        docker:"library/metawrap:1.2";
	cpu : "20" ; 
	memory : "20G"
    }
}

task seqkit_filter_len{
	File fasta 
	Int min_len = 1500
	command{ 
		seqkit seq -m 1500 ${fasta} > cut_len.fa
	} 
	output{
	File filter_len_fa = "cut_len.fa"
	}
	runtime{
		docker : "library/seqkit:2.9.0";
		cpu : 1;
		memory : "2G"
		
	}

}
