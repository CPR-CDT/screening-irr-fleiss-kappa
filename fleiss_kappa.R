# Fleiss' kappa for title/abstract screening IRR (6 reviewers, include = 1 / exclude = 0)
# Usage (from this folder):  Rscript fleiss_kappa.R  [path/to/IRR_Test.xlsx]

pkgs <- c("readxl", "irr")
missing_pkgs <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_pkgs)) install.packages(missing_pkgs, repos = "https://cloud.r-project.org")
library(readxl)
library(irr)

args <- commandArgs(trailingOnly = TRUE)
xlsx <- if (length(args)) args[1] else "IRR_Test.xlsx"

dat <- read_excel(xlsx, sheet = "IRR")
ratings <- as.data.frame(dat[, grep("^asreview_label", names(dat))])
names(ratings) <- sub("asreview_label \\((.*)\\)", "\\1", names(ratings))
rownames(ratings) <- dat$record_id
ratings[] <- lapply(ratings, function(x) suppressWarnings(as.integer(x)))

cat("Reviewers:", paste(names(ratings), collapse = ", "), "\n")
cat("Papers:", nrow(ratings), "\n")
cat("Missing ratings per reviewer:\n"); print(colSums(is.na(ratings)))
cat("Inclusion rate per reviewer:\n"); print(round(colMeans(ratings, na.rm = TRUE), 3))

incomplete <- rownames(ratings)[!complete.cases(ratings)]
if (length(incomplete)) {
  cat("\nWARNING: record_ids with a missing rating (excluded from Fleiss' kappa):",
      paste(incomplete, collapse = ", "), "\n")
}
complete <- ratings[complete.cases(ratings), ]

# Fleiss' kappa (requires complete cases)
fk <- kappam.fleiss(complete)
print(fk)

# 95% bootstrap CI (resampling papers)
set.seed(2026)
boot_k <- replicate(2000, kappam.fleiss(complete[sample(nrow(complete), replace = TRUE), ])$value)
ci <- quantile(boot_k, c(0.025, 0.975), na.rm = TRUE)
cat(sprintf("95%% bootstrap CI: [%.3f, %.3f]\n", ci[1], ci[2]))

# Cicchetti (1994) interpretation
k <- fk$value
label <- if (k < 0.40) "poor" else if (k < 0.60) "fair" else if (k < 0.75) "good" else "excellent"
cat(sprintf("\nFleiss' kappa = %.3f (n = %d papers, %d raters) -> %s agreement (Cicchetti, 1994)\n",
            k, nrow(complete), ncol(complete), label))
cat(if (k >= 0.75) "Threshold of 0.75 MET: proceed.\n" else "Threshold of 0.75 NOT met: discuss disagreements and re-calibrate before proceeding.\n")

# Sensitivity check using all 100 papers (Krippendorff's alpha tolerates missing ratings)
ka <- kripp.alpha(t(as.matrix(ratings)), method = "nominal")
cat(sprintf("Sensitivity: Krippendorff's alpha (all %d papers, missing allowed) = %.3f\n",
            nrow(ratings), ka$value))

# Per-paper disagreements, for the consensus meeting
disagree <- ratings[apply(ratings, 1, function(r) length(unique(na.omit(r))) > 1), ]
write.csv(cbind(record_id = rownames(disagree), title = dat$title[match(rownames(disagree), dat$record_id)], disagree),
          "irr_disagreements.csv", row.names = FALSE)
cat(sprintf("%d papers with at least one disagreement written to irr_disagreements.csv\n", nrow(disagree)))
