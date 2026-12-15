


cd /home/kman/detectLnc/bowtieOutput/separatedBams


for prefix in $(ls *.bam | sed -r 's/.bam//' | uniq)
do


samtools fastq \
  -1 ../../FASTQ_Output/${prefix}_R1.fastq.gz \
  -2 ../../FASTQ_Output/${prefix}_R2.fastq.gz \
  ${prefix}.bam





done
