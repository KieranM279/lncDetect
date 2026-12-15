cd /home/kman/detectLnc


# Generate the indexed dataset
echo "Indexing the genome..."
bowtie2-build gencode.v49.lncRNA_transcripts.fa gencode_lncRNA

# Make the directory for the genome and move nonsense to it
mkdir indexed_genome
mv *.bt2 indexed_genome

# Make a directory for the bowtie alignment
mkdir bowtie_output

# Move to the file with the FASTQ files
cd ./fastq_files


# Align each one to the genome
for prefix in $(ls *.fq.gz | sed -r 's/_[12].fq.gz//' | uniq)
do

echo "Aligning ${prefix} to genome..."

bowtie2 -x ../indexed_genome/gencode_lncRNA \
  -1 ${prefix}_1.fq.gz \
  -2 ${prefix}_2.fq.gz \
  --very-sensitive \
  -p 32 \
  | samtools view -b -o ../bowtie_output/${prefix}.bam

done


## Separate out the bam files by aligned and not aligned

# Move to the output directory
cd ../bowtie_output

for bam in *.bam
do

    prefix=$(basename ${bam} .bam)

    echo "Separating the bam files for ${prefix}..."

    # mapped = lncRNA
    samtools view -b -F 4 ${bam} > ${prefix}_lncRNA.bam

    # Delete the unseparated file
    rm ${prefix}.bam

    # Sort lncRNA BAM
    echo "Sorting ${prefix}_lncRNA.bam..."
    samtools sort "${prefix}_lncRNA.bam" -o "${prefix}_lncRNA_sorted.bam"

    # Indexing the lncRNA BAM
    samtools index "${prefix}_lncRNA_sorted.bam"

    # Generating lncRNA statistics
    echo "Generating idxstats..."
    samtools idxstats "${prefix}_lncRNA_sorted.bam" > "${prefix}_lncRNA_idxstats.txt"

    # Delete the bam file also to save space
    rm ${prefix}_lncRNA.bam



done

