
library("ShortRead")
library("parallel")
#library("pbmcapply")
library("ggplot2")

setwd("/home/kman/detectLnc/FASTQ_Output")



n_cores <- 16
filename <- "../ithemba_retrospective_GC_dist.csv"



# --------------------------------------------------
# Function to calculate GC distribution for one file
# --------------------------------------------------

getGC <- function(filename) {
  
  fq <- FastqStreamer(filename, n = 100000)
  
  on.exit(close(fq))
  
  gc_counts <- numeric()
  total_reads <- 0
  
  repeat {
    
    reads <- yield(fq)
    
    if (length(reads) == 0) break
    
    sequences <- sread(reads)
    
    # Calculate GC percentage
    gc <- letterFrequency(sequences, letters = c("G", "C"))
    
    gc_percent <- rowSums(gc) / width(sequences) * 100
    
    # Accumulate counts
    batch_counts <- table(gc_percent)
    
    for (i in names(batch_counts)) {
      
      if (i %in% names(gc_counts)) {
        gc_counts[i] <- gc_counts[i] + batch_counts[i]
      } else {
        gc_counts[i] <- batch_counts[i]
      }
      
    }
    
    total_reads <- total_reads + length(reads)
    
  }
  
  # Return a data frame
  data.frame(
    gc = as.numeric(names(gc_counts)),
    filename = filename,
    frequency = as.numeric(gc_counts),
    total = total_reads
  )
}


# --------------------------------------------------
# Identify FASTQ files
# --------------------------------------------------

files <- list.files(
  ".",
  pattern = "\\.fastq\\.gz$",
  full.names = TRUE
)

# --------------------------------------------------
# Parallel processing
# --------------------------------------------------


# Number of workers if not specified
if (is.na(n_cores)) {
  n_cores <- max(1, detectCores() - 1)
}


# Process all FASTQ files in parallel

results <- pbmcapply::pbmclapply(
  files,
  getGC,
  mc.cores = n_cores,
  mc.preschedule = FALSE,
  ignore.interactive = FALSE
)

# --------------------------------------------------
# Combine all files into one dataset
# --------------------------------------------------

df <- do.call(rbind, results)

# --------------------------------------------------
# Calculate percentage of reads
# --------------------------------------------------

df$perc_reads <- (df$frequency / df$total) * 100

# Order by filename and GC content
df <- df[order(df$filename, df$gc), ]

# Reset row names
rownames(df) <- NULL

# --------------------------------------------------
# Output
# --------------------------------------------------


# Save dataset
write.csv(df, filename, row.names = FALSE)

