
cd /home/kman/detectLnc/bowtieOutput

for bam in /home/kman/detectLnc/bowtieOutput/*.bam
do

    prefix=$(basename ${bam} .bam)

    # mapped = lncRNA
    samtools view -b -F 4 ${bam} > separatedBams/${prefix}_lncRNA.bam

    # unmapped = non-lncRNA
    samtools view -b -f 4 ${bam} > separatedBams/${prefix}_nonlncRNA.bam

done
