import "./structure.wdl"

workflow sample_fastq_cleanup{
    Sample raw_sample
    Host host

    call trim { 
        input: 
        r1 = raw_sample.fastq1 , 
        r2= raw_sample.fastq2, 
        prefix = raw_sample.prefix 
    }
    call fastp{ 
        input: 
        Fq1 = trim.trimmed_r1 , 
        Fq2 = trim.trimmed_r2, 
        sampleName = raw_sample.prefix 
    }
    call host_filter{ 
        input: 
        host_fasta = host.host_bowtie2_index,
	prefix = raw_sample.prefix, 
        fq1 = fastp.R1,
        fq2 = fastp.R2
    }
    call fastqc as r1_qc { input: Fq = host_filter.host_remove_r1 , prefix = raw_sample.prefix ,side= "r1"}
    call fastqc as r2_qc { input: Fq = host_filter.host_remove_r2 , prefix = raw_sample.prefix ,side= "r2"}

    output{
	Sample clean_data = Sample {
		"prefix" : raw_sample.prefix,
		"fastq1" : host_filter.host_remove_r1 ,
                "fastq2" : host_filter.host_remove_r2 
	}
    }
}

task trim{
    File r1 
    File r2 
    String prefix 
    command{
        java -jar /Trimmomatic-0.39/trimmomatic-0.39.jar PE -threads 24 -phred33 ${r1} ${r2} ${prefix}_trimmed.r1.fq.gz ${prefix}_unpaired.r1.fq.gz ${prefix}_trimmed.r2.fq.gz ${prefix}_unpaired.r2.fq.gz ILLUMINACLIP:/Trimmomatic-0.39/adapters/TruSeq3-PE.fa:2:30:10:8:true LEADING:3 TRAILING:3 SLIDINGWINDOW:4:15 MINLEN:51   
    }
    output{
        File trimmed_r1 = "${prefix}_trimmed.r1.fq.gz"
        File trimmed_r2 = "${prefix}_trimmed.r2.fq.gz"
    }
    runtime{
        docker:"library/trimmomatic:0.39"
        cpu:"24"
        memory:"20G"
    }
}

task fastp{
  File Fq1
  File Fq2
  String sampleName
  command {
   fastp -i ${Fq1} -I ${Fq2} -o ${sampleName}_R1.fastq.gz -O ${sampleName}_R2.fastq.gz -G -j ${sampleName}.json -h ${sampleName}.html
  }
  output {
        File R1 ="${sampleName}_R1.fastq.gz"
        File R2 ="${sampleName}_R2.fastq.gz"
        File json ="${sampleName}.json"
        File html ="${sampleName}.html"
  }
  runtime{
     docker:"library/fastp:0.24.0"
     cpu:"5"
     memory:"10GB"
  }
}

task fastqc{
  File Fq
  String prefix
  String side
  String path =  prefix + "_cleanreads_" + side

  command {
         mkdir ${path}
         fastqc --extract ${Fq} -o ${path}
  }
        output{
                File fastqc_result = "${path}"
        }
  runtime{
     docker:"library/metawrap:1.2"
     cpu:"1"
     memory:"5GB"
  }

}

task host_filter{
    File host_fasta
    File fq1
    File fq2
    String prefix
    command{
        bowtie2 -p 8 -x ${host_fasta} -1 ${fq1} -2 ${fq2}  --very-sensitive-local --un-conc-gz SAMPLE_host_removed 
        mv SAMPLE_host_removed.1 ${prefix}_host_removed_R1.fastq.gz
        mv SAMPLE_host_removed.2 ${prefix}_host_removed_R2.fastq.gz
    }
    output{
        File host_remove_r1 = "${prefix}_host_removed_R1.fastq.gz"
        File host_remove_r2 = "${prefix}_host_removed_R2.fastq.gz"
    }
    runtime{
        docker:"library/metawrap:1.2";
        cpu:"8";
        memory : "20G"
    }

}
