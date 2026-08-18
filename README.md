# Getting and Cleaning Data — Course Project

Turns the UCI *Human Activity Recognition Using Smartphones* data into a tidy
data set, as specified by the course project brief.

- **[`run_analysis.R`](run_analysis.R)** — the single script that does all the work
- **[`CodeBook.md`](CodeBook.md)** — the data, the variables, and every transformation
- **`tidy_data.txt`** — the submitted tidy data set (180 × 68)

---

## How to run it

From R or RStudio, with this repo as the working directory:

```r
source("run_analysis.R")
```

Nothing needs to be installed and nothing needs to be downloaded by hand.
The script uses **base R only** — no `dplyr`, no `data.table` — so it runs on
a clean R installation. If the raw data is not already present it downloads
and unzips it on the first run (≈60 MB); later runs detect the existing
`UCI HAR Dataset/` directory and skip straight to the analysis.

Runtime is roughly one minute, most of it spent reading `X_train.txt`.

Verified on R 4.5.0.

---

## What it produces

| File | Dimensions | What it is |
|---|---|---|
| `merged_data.txt` | 10299 × 68 | the result of steps 1–4: every observation, with the subject, the activity, and the 66 selected measurements |
| `tidy_data.txt` | 180 × 68 | the result of step 5: the mean of each of those 66 measurements, for each subject and each activity |

`tidy_data.txt` is the deliverable. Read it back with:

```r
data <- read.table("tidy_data.txt", header = TRUE)
```

Note `header = TRUE` — without it the names row is treated as data.

---

## How the script works

The five numbered sections of `run_analysis.R` map one-to-one onto the five
requirements in the brief.

**Step 1 — Merge the training and the test sets.**
The 30 volunteers were split by the data providers into a training set (21
subjects, 7352 rows) and a test set (9 subjects, 2947 rows). Each set is
spread across three files that share a row order — the subject IDs, the
activity codes, and the 561 features. The three are joined column-wise, then
the two sets are stacked row-wise, giving 10299 observations.

**Step 2 — Extract the mean and standard deviation measurements.**
Keeps the 66 columns whose name ends in `-mean()` or `-std()`. `meanFreq()`
and the `angle(...Mean...)` variables are excluded — the reasoning is set out
in the code book, since this is the one step where reasonable people pick
different column counts. Columns are selected by index rather than by name
because `features.txt` contains duplicate names elsewhere in the file.

**Step 3 — Descriptive activity names.**
The activity codes 1–6 become a factor labelled `WALKING`,
`WALKING_UPSTAIRS`, `WALKING_DOWNSTAIRS`, `SITTING`, `STANDING`, `LAYING`.

**Step 4 — Descriptive variable names.**
Abbreviations are expanded and punctuation dropped, so
`tBodyAcc-mean()-X` becomes `TimeBodyAccelerometerMeanX`. The `BodyBody`
typo in the source data is collapsed to `Body`.

**Step 5 — The second, independent tidy data set.**
`aggregate()` takes the mean of every measurement within each
(subject, activity) pair: 30 × 6 = 180 rows.

---

## Why the output is tidy

- Each variable is one column — 68 of them: 2 keys plus 66 measurements.
- Each observation is one row — one per subject–activity pair.
- One observational unit, one table.

The data is in wide form, which is the tidy form here: the 66 columns are
genuinely different variables (different sensors, axes, and statistics),
not repeated levels of a single variable.

---

## Source

Anguita, D., Ghio, A., Oneto, L., Parra, X. and Reyes-Ortiz, J.L. (2013).
*A Public Domain Dataset for Human Activity Recognition Using Smartphones.*
21st European Symposium on Artificial Neural Networks (ESANN 2013).

<http://archive.ics.uci.edu/ml/datasets/Human+Activity+Recognition+Using+Smartphones>
