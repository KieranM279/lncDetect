#!/bin/bash

while getopts "f:t:i:" opt; do
    case "$opt" in
        f) genome="$OPTARG" ;;
        t) threads="$OPTARG" ;;
        i) input_dir="$OPTARG" ;;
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

# Check input directory
if [[ ! -d "$input_dir" ]]; then
    echo "Error: Input directory does not exist: $input_dir"
    exit 1
fi

echo "Genome: $genome"
echo "Threads: $threads"
echo "Input directory: $input_dir"


cd "$(dirname "$0")"

# Generate the indexed dataset
echo "Indexing the genome..."
bowtie2-build "$genome" gencode_lncRNA

# Make the directory for the genome and move nonsense to it
mkdir -p indexed_genome
mv *.bt2 indexed_genome

# Make a directory for the bowtie alignment
mkdir -p bowtie_output

# Move to the file with the FASTQ files
cd "$input_dir"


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


separate_bam() {

    bam="$1"
    prefix="${bam%.bam}"

    echo "Separating ${prefix}..."

    # Mapped = lncRNA
    samtools view -b -F 4 \
        "$bam" > "${prefix}_lncRNA.bam"

    # Unmapped = non-lncRNA
    samtools view -b -f 4 \
        "$bam" > "${prefix}_nonlncRNA.bam"

    # Delete original BAM after successful separation
    rm "$bam"

    echo "Finished separating ${prefix}"

}

export -f process_bam

echo "Separating BAM files in parallel..."

parallel --halt soon,fail=1 \
    -j "$threads" \
    separate_bam ::: *.bam



echo "Converting alignment files to FASTQ..."

process_fastq() {

    bam="$1"
    prefix="${bam%.bam}"

    echo "Converting ${prefix}..."

    samtools fastq \
        -1 "../FASTQ_Output/${prefix}_R1.fastq.gz" \
        -2 "../FASTQ_Output/${prefix}_R2.fastq.gz" \
        "$bam"

    echo "Finished converting ${prefix}"

}

export -f process_fastq

parallel --halt soon,fail=1 \
    -j "$threads" \
    process_fastq ::: *_lncRNA.bam *_nonlncRNA.bam




