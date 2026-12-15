cd /home/kman/detectLnc


#!/bin/bash

while getopts "f:t:" opt; do
    case "$opt" in
        f) genome="$OPTARG" ;;
        t) threads="$OPTARG" ;;
        \?)
            echo "Invalid option: -$OPTARG"
            exit 1
            ;;
        :)
            echo "Option -$OPTARG requires an argument"
            exit 1
            ;;
    esac
done

echo "Genome file: $genome"
echo "Number of cores: $threads"


# Generate the indexed dataset
echo "Indexing the genome..."
bowtie2-build "$genome" gencode_lncRNA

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
  -p "$threads" \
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

    # unmapped = non-lncRNA
    samtools view -b -f 4 ${bam} > ${prefix}_nonlncRNA.bam

    # Delete the unseparated file
    rm ${prefix}.bam

done



echo "Converting aligment files to FASTQ"

for prefix in $(ls *.bam | sed -r 's/.bam//' | uniq)
do


samtools fastq \
  -1 ../FASTQ_Output/${prefix}_R1.fastq.gz \
  -2 ../FASTQ_Output/${prefix}_R2.fastq.gz \
  ${prefix}.bam

done

