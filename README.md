# Long non-coding identification


```shell
bowtie2 -x ../indexed_genome/gencode_lncRNA \
  -1 ${prefix}_1.fq.gz \
  -2 ${prefix}_2.fq.gz \
  --very-sensitive \
  -p 32 \
  | samtools view -b -o ../bowtie_output/${prefix}.bam
```


```shell
    # mapped = lncRNA
    samtools view -b -F 4 ${bam} > ${prefix}_lncRNA.bam

    # unmapped = non-lncRNA
    samtools view -b -f 4 ${bam} > ${prefix}_nonlncRNA.bam
```



```shell
samtools fastq \
  -1 ../FASTQ_Output/${prefix}_R1.fastq.gz \
  -2 ../FASTQ_Output/${prefix}_R2.fastq.gz \
  ${prefix}.bam
```


```mermaid
graph TD;
    Z((&lt;img src&#61;&#39;https://raw.githubusercontent.com/KieranM279/lncDetect/main/images/pre-sep.png&#39; width&#61;&#39;desired_width&#39; /&gt;)) --> A;
    subgraph BOWTIE["Bowtie2 alignment"]
    A["FASTQ files"]-->B["Binary alignment file (BAM)"];
    C["gencode.v49.lncRNA_transcripts.fa"]-->B;
    end
    subgraph SAMTOOLS["SAMtools"]
    B-->D["Aligned reads (BAM)"];
    B-->E["Unaligned reads (BAM)"];
    D-->F["Lnc FASTQ"];
    E-->G["Non-Lnc FASTQ"];
    end
    G-->I[Non-lncRNA GC distribution<br/><img src='https://raw.githubusercontent.com/KieranM279/lncDetect/main/images/nonlnc.png' width='200'>];


    F-->H[Non-lncRNA GC distribution<br/><img src='https://raw.githubusercontent.com/KieranM279/lncDetect/main/images/nonlnc.png' width='200'>];


    style BOWTIE stroke-width:2px,rx:5
    style SAMTOOLS stroke-width:2px,rx:5

```

