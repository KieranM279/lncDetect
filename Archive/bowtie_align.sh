


cd /home/kman/detectLnc


# Generate the indexed dataset
bowtie2-build gencode.v49.lncRNA_transcripts.fa gencode_lncRNA

# Make the directory for the genome and move nonsense to it
mkdir bowtie2_index
mv *.bt2 bowtie2_index

# Move to the file with the FASTQ files
cd /home/kman/detectLnc/fastq_files

# Align each one to the genome
for prefix in $(ls *.fq.gz | sed -r 's/_[12].fq.gz//' | uniq)
do

bowtie2 -x ../bowtie2_index/gencode_lncRNA \
  -1 ${prefix}_1.fq.gz \
  -2 ${prefix}_2.fq.gz \
  --very-sensitive \
  -p 16 \
  | samtools view -b -o /home/kman/detectLnc/bowtieOutput/${prefix}.bam


done

