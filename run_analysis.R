# ==================================================================
# run_analysis.R
#
# Getting and Cleaning Data - Course Project
#
# Builds a tidy data set from the UCI "Human Activity Recognition
# Using Smartphones" data, then summarises it.
#
# Outputs (written to the working directory):
#   merged_data.txt  10299 x 68  one row per observation
#   tidy_data.txt      180 x 68  mean of each variable, per
#                                subject per activity
#
# The script is self-contained: if the raw data is not present it is
# downloaded and unzipped first. Base R only - no packages required.
# ==================================================================


## ---- 0. Acquire the raw data -------------------------------------

dataUrl <- paste0("https://d396qusza40orc.cloudfront.net/",
                  "getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip")
zipFile <- "UCI_HAR_Dataset.zip"
dataDir <- "UCI HAR Dataset"

if (!file.exists(dataDir)) {
    if (!file.exists(zipFile)) {
        message("Downloading raw data ...")
        download.file(dataUrl, destfile = zipFile, mode = "wb")
    }
    message("Unzipping raw data ...")
    unzip(zipFile)
}

# Helper: build a path inside the unzipped data directory
raw <- function(...) file.path(dataDir, ...)


## ---- 1. Merge the training and the test sets ---------------------
#
# Each set is split across three files that share a row order:
#   subject_*.txt  which volunteer (1-30) produced the row
#   y_*.txt        which activity (coded 1-6) the row records
#   X_*.txt        the 561 measured features
#
# So the sets are assembled column-wise, then stacked row-wise.

message("Reading training set ...")
subjectTrain <- read.table(raw("train", "subject_train.txt"))
yTrain       <- read.table(raw("train", "y_train.txt"))
xTrain       <- read.table(raw("train", "X_train.txt"), colClasses = "numeric")

message("Reading test set ...")
subjectTest  <- read.table(raw("test", "subject_test.txt"))
yTest        <- read.table(raw("test", "y_test.txt"))
xTest        <- read.table(raw("test", "X_test.txt"), colClasses = "numeric")

subject <- rbind(subjectTrain, subjectTest)   # 10299 x 1
activity <- rbind(yTrain, yTest)              # 10299 x 1
features <- rbind(xTrain, xTest)              # 10299 x 561

names(subject)  <- "subject"
names(activity) <- "activity"


## ---- 2. Extract only the mean and standard deviation -------------
#
# features.txt names all 561 columns. The measurements that are
# genuinely a mean or a standard deviation of a signal are exactly
# those whose name ends in "-mean()" or "-std()" (66 columns).
#
# Deliberately excluded:
#   meanFreq()   a weighted average of frequency components - a
#                different quantity, not the mean of a measurement
#   angle(...Mean...)  angles between vectors, derived from means
#                      rather than being means themselves
#
# Columns are selected by INDEX, not by name: features.txt contains
# duplicate names elsewhere in the file, and subsetting by name would
# be ambiguous.

featureNames <- read.table(raw("features.txt"),
                           stringsAsFactors = FALSE)[, 2]

keep <- sort(c(grep("-mean()", featureNames, fixed = TRUE),
               grep("-std()",  featureNames, fixed = TRUE)))
features <- features[, keep]
featureNames <- featureNames[keep]

stopifnot(length(keep) == 66)


## ---- 3. Use descriptive activity names ---------------------------
#
# Replace the integer codes 1-6 with the labels in
# activity_labels.txt (WALKING, SITTING, LAYING, ...).

activityLabels <- read.table(raw("activity_labels.txt"),
                             stringsAsFactors = FALSE)

activity$activity <- factor(activity$activity,
                            levels = activityLabels[, 1],
                            labels = activityLabels[, 2])


## ---- 4. Label with descriptive variable names --------------------
#
# The raw names are terse and contain characters that are awkward in
# R ( "tBodyAcc-mean()-X" ). Expand the abbreviations and strip the
# punctuation, so the name states what the column holds:
#
#   tBodyAcc-mean()-X  ->  TimeBodyAccelerometerMeanX
#
# "BodyBody" is a known typo in the source data and is collapsed
# back to "Body".

n <- featureNames
n <- gsub("[()]", "", n)                        # drop parentheses
n <- sub("^t", "Time", n)                       # t... = time domain
n <- sub("^f", "Frequency", n)                  # f... = FFT applied
n <- gsub("BodyBody", "Body", n)                # source typo
n <- gsub("Acc", "Accelerometer", n)
n <- gsub("Gyro", "Gyroscope", n)
n <- gsub("Mag", "Magnitude", n)
n <- gsub("-mean", "Mean", n)
n <- gsub("-std", "StandardDeviation", n)
n <- gsub("-", "", n)                           # separators no longer needed

names(features) <- n

merged <- cbind(subject, activity, features)    # 10299 x 68


## ---- 5. Average of each variable, per activity per subject -------
#
# 30 subjects x 6 activities = 180 rows, each column the mean of the
# observations belonging to that pair.

tidy <- aggregate(. ~ subject + activity, data = merged, FUN = mean)
tidy <- tidy[order(tidy$subject, tidy$activity), ]
rownames(tidy) <- NULL


## ---- Write the results -------------------------------------------

write.table(merged, "merged_data.txt", row.names = FALSE)
write.table(tidy,   "tidy_data.txt",   row.names = FALSE)

message("Done.")
message("  merged_data.txt : ", nrow(merged), " x ", ncol(merged))
message("  tidy_data.txt   : ", nrow(tidy),   " x ", ncol(tidy))
