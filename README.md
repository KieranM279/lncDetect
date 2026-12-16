# Long non-coding identification


## Usage
```shell
bash lnc_separator.sh -f gencode.v49.lncRNA_transcripts.fa -t 4
```
## Dependencies
- bowtie2
- SAMtools

## Worflow of the shell script lnc_separator.sh

```mermaid
graph TD;
    Z["Problem FASTQ %GC distribution"]-->A;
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
    G-->I[Non-lncRNA %GC distribution];


    F-->H[lncRNA %GC distribution];


    style BOWTIE stroke-width:2px,rx:5
    style SAMTOOLS stroke-width:2px,rx:5

```



## Output structure
```
lncDetect/
├── indexed_genome/
│   └── gencode_lncRNA.*
├── bowtie_output/
│   ├── sample1_lncRNA.bam
│   ├── sample1_nonlncRNA.bam
│   ├── sample2_lncRNA.bam
│   └── sample2_nonlncRNA.bam
└── FASTQ_Output/
    ├── sample1_lncRNA_R1.fastq.gz
    ├── sample1_lncRNA_R2.fastq.gz
    ├── sample1_nonlncRNA_R1.fastq.gz
    └── ...

```

| FASTQ %GC distribution | non-lncRNA FASTQ %GC distribution | lncRNA FASTQ %GC distribution |
| --- | --- | -- |
| <img src="https://github.com/KieranM279/lncDetect/blob/main/images/pre-sep.png" width="300"> | <img src="https://github.com/KieranM279/lncDetect/blob/main/images/nonlnc.png" width="300"> | <img src="https://github.com/KieranM279/lncDetect/blob/main/images/lnc.png" width="300"> |


<img src="https://github.com/KieranM279/lncDetect/blob/main/images/pre-sep.png" width="300">
<img src="https://github.com/KieranM279/lncDetect/blob/main/images/nonlnc.png" width="300">
<img src="https://github.com/KieranM279/lncDetect/blob/main/images/lnc.png" width="300">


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