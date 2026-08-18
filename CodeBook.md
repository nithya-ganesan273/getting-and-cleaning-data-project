# Code Book

Describes the data, the variables, and the transformations performed by
[`run_analysis.R`](run_analysis.R).

---

## 1. Source data

The raw data is the **Human Activity Recognition Using Smartphones Data Set**
(Anguita et al., UCI Machine Learning Repository).

- Description: <http://archive.ics.uci.edu/ml/datasets/Human+Activity+Recognition+Using+Smartphones>
- Download used by the script: <https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip>

Thirty volunteers aged 19–48 each performed six activities while wearing a
Samsung Galaxy S II on the waist. The phone's accelerometer and gyroscope
recorded 3-axial linear acceleration and 3-axial angular velocity at 50 Hz.
The signals were filtered for noise, then split into fixed-width sliding
windows of 2.56 s with 50% overlap (128 readings per window). Each window
yields **one observation** of 561 derived features.

The volunteers were partitioned by the data providers into a training set
(21 subjects, 7352 observations) and a test set (9 subjects, 2947
observations). This project recombines them.

### Files used

| File | Contents |
|---|---|
| `features.txt` | names of the 561 feature columns |
| `activity_labels.txt` | maps activity codes 1–6 to names |
| `train/X_train.txt`, `test/X_test.txt` | the feature values |
| `train/y_train.txt`, `test/y_test.txt` | activity code per row |
| `train/subject_train.txt`, `test/subject_test.txt` | subject ID per row |

The `Inertial Signals/` directories are **not** used: they hold the raw
windowed sensor readings from which the 561 features were already derived,
and the project asks only about the derived measurements.

---

## 2. Transformations

The five steps below correspond one-to-one with the numbered sections of
`run_analysis.R`.

### Step 1 — Merge the training and test sets

Within each set the three files share a row order, so `subject_*`, `y_*` and
`X_*` are joined column-wise; the training and test sets are then stacked
row-wise. Result: **10299 × 563**.

### Step 2 — Extract the mean and standard deviation measurements

Kept: the 66 columns whose name in `features.txt` ends in `-mean()` or
`-std()`.

Two families of names were **deliberately excluded**:

- **`meanFreq()`** — the weighted average of the frequency components of a
  signal. It is a property *of a distribution*, not the mean of a measured
  variable, so it is a different quantity from the `-mean()` columns.
- **`angle(...Mean...)`** — angles between vectors. These are *derived from*
  mean values rather than being means of a measurement.

Reading the requirement as "measurements on the mean and standard deviation
for each measurement" therefore gives exactly the 66 `-mean()`/`-std()`
columns. (A wider reading that keeps `meanFreq()` would give 79. The narrow
reading is used here and stated explicitly so the choice is reviewable.)

Columns are selected **by index rather than by name**, because
`features.txt` contains duplicate names among the `bandsEnergy` features and
name-based subsetting would be ambiguous.

### Step 3 — Descriptive activity names

The integer codes in `y_*.txt` are replaced by a factor with the labels from
`activity_labels.txt`:

| Code | Label |
|---|---|
| 1 | `WALKING` |
| 2 | `WALKING_UPSTAIRS` |
| 3 | `WALKING_DOWNSTAIRS` |
| 4 | `SITTING` |
| 5 | `STANDING` |
| 6 | `LAYING` |

### Step 4 — Descriptive variable names

Abbreviations were expanded and punctuation removed, so each name states
what the column holds. Applied in order:

| Rule | Rationale |
|---|---|
| `()` removed | not valid in an R name |
| leading `t` → `Time` | time-domain signal |
| leading `f` → `Frequency` | an FFT was applied |
| `BodyBody` → `Body` | a known typo in the source data |
| `Acc` → `Accelerometer` | |
| `Gyro` → `Gyroscope` | |
| `Mag` → `Magnitude` | |
| `-mean` → `Mean` | |
| `-std` → `StandardDeviation` | |
| `-` removed | separator no longer needed |

For example `tBodyAcc-mean()-X` becomes `TimeBodyAccelerometerMeanX`.

### Step 5 — The second, independent tidy data set

`tidy_data.txt` holds the **mean of each of the 66 variables for each
(subject, activity) pair**: 30 subjects × 6 activities = **180 rows**, sorted
by subject then activity.

---

## 3. Tidiness

`tidy_data.txt` satisfies Wickham's criteria:

- each variable forms a column (68 columns: 2 keys + 66 measurements);
- each observation forms a row (one per subject–activity pair);
- the single observational unit — a subject performing an activity — is in
  one table.

It is in **wide** form, which is tidy here because the 66 columns are
genuinely distinct variables (different sensors, axes, and statistics), not
levels of one underlying variable.

---

## 4. Variables

### Key variables

| Variable | Type | Values | Description |
|---|---|---|---|
| `subject` | integer | 1–30 | ID of the volunteer |
| `activity` | factor | the 6 labels above | activity being performed |

### Measurement variables

All 66 measurement variables are **numeric averages of a normalised
quantity, and are therefore unitless and bounded to [-1, 1]**. The original
accelerometer readings were in standard gravity units (g) and the gyroscope
readings in radians/second, but the source data was already normalised
before distribution, so the units do not survive into these columns.

In `tidy_data.txt` each is the mean, over that subject–activity pair, of the
correspondingly-named column in `merged_data.txt`.

Names are composed from these parts:

| Part | Meaning |
|---|---|
| `Time` / `Frequency` | time-domain signal, or FFT applied to it |
| `Body` / `Gravity` | body-motion component, or gravitational component |
| `Accelerometer` / `Gyroscope` | source sensor |
| `Jerk` | jerk: the time derivative of the signal |
| `Magnitude` | Euclidean norm of the three axes |
| `Mean` / `StandardDeviation` | statistic computed over the window |
| `X` / `Y` / `Z` | axis; absent when the variable is a `Magnitude` |

### The 66 measurement variables

In column order as they appear in the output files.

1. `TimeBodyAccelerometerMeanX`
2. `TimeBodyAccelerometerMeanY`
3. `TimeBodyAccelerometerMeanZ`
4. `TimeBodyAccelerometerStandardDeviationX`
5. `TimeBodyAccelerometerStandardDeviationY`
6. `TimeBodyAccelerometerStandardDeviationZ`
7. `TimeGravityAccelerometerMeanX`
8. `TimeGravityAccelerometerMeanY`
9. `TimeGravityAccelerometerMeanZ`
10. `TimeGravityAccelerometerStandardDeviationX`
11. `TimeGravityAccelerometerStandardDeviationY`
12. `TimeGravityAccelerometerStandardDeviationZ`
13. `TimeBodyAccelerometerJerkMeanX`
14. `TimeBodyAccelerometerJerkMeanY`
15. `TimeBodyAccelerometerJerkMeanZ`
16. `TimeBodyAccelerometerJerkStandardDeviationX`
17. `TimeBodyAccelerometerJerkStandardDeviationY`
18. `TimeBodyAccelerometerJerkStandardDeviationZ`
19. `TimeBodyGyroscopeMeanX`
20. `TimeBodyGyroscopeMeanY`
21. `TimeBodyGyroscopeMeanZ`
22. `TimeBodyGyroscopeStandardDeviationX`
23. `TimeBodyGyroscopeStandardDeviationY`
24. `TimeBodyGyroscopeStandardDeviationZ`
25. `TimeBodyGyroscopeJerkMeanX`
26. `TimeBodyGyroscopeJerkMeanY`
27. `TimeBodyGyroscopeJerkMeanZ`
28. `TimeBodyGyroscopeJerkStandardDeviationX`
29. `TimeBodyGyroscopeJerkStandardDeviationY`
30. `TimeBodyGyroscopeJerkStandardDeviationZ`
31. `TimeBodyAccelerometerMagnitudeMean`
32. `TimeBodyAccelerometerMagnitudeStandardDeviation`
33. `TimeGravityAccelerometerMagnitudeMean`
34. `TimeGravityAccelerometerMagnitudeStandardDeviation`
35. `TimeBodyAccelerometerJerkMagnitudeMean`
36. `TimeBodyAccelerometerJerkMagnitudeStandardDeviation`
37. `TimeBodyGyroscopeMagnitudeMean`
38. `TimeBodyGyroscopeMagnitudeStandardDeviation`
39. `TimeBodyGyroscopeJerkMagnitudeMean`
40. `TimeBodyGyroscopeJerkMagnitudeStandardDeviation`
41. `FrequencyBodyAccelerometerMeanX`
42. `FrequencyBodyAccelerometerMeanY`
43. `FrequencyBodyAccelerometerMeanZ`
44. `FrequencyBodyAccelerometerStandardDeviationX`
45. `FrequencyBodyAccelerometerStandardDeviationY`
46. `FrequencyBodyAccelerometerStandardDeviationZ`
47. `FrequencyBodyAccelerometerJerkMeanX`
48. `FrequencyBodyAccelerometerJerkMeanY`
49. `FrequencyBodyAccelerometerJerkMeanZ`
50. `FrequencyBodyAccelerometerJerkStandardDeviationX`
51. `FrequencyBodyAccelerometerJerkStandardDeviationY`
52. `FrequencyBodyAccelerometerJerkStandardDeviationZ`
53. `FrequencyBodyGyroscopeMeanX`
54. `FrequencyBodyGyroscopeMeanY`
55. `FrequencyBodyGyroscopeMeanZ`
56. `FrequencyBodyGyroscopeStandardDeviationX`
57. `FrequencyBodyGyroscopeStandardDeviationY`
58. `FrequencyBodyGyroscopeStandardDeviationZ`
59. `FrequencyBodyAccelerometerMagnitudeMean`
60. `FrequencyBodyAccelerometerMagnitudeStandardDeviation`
61. `FrequencyBodyAccelerometerJerkMagnitudeMean`
62. `FrequencyBodyAccelerometerJerkMagnitudeStandardDeviation`
63. `FrequencyBodyGyroscopeMagnitudeMean`
64. `FrequencyBodyGyroscopeMagnitudeStandardDeviation`
65. `FrequencyBodyGyroscopeJerkMagnitudeMean`
66. `FrequencyBodyGyroscopeJerkMagnitudeStandardDeviation`

---

## 5. Output files

| File | Dimensions | Description |
|---|---|---|
| `merged_data.txt` | 10299 x 68 | steps 1-4: every observation, keys + the 66 selected measurements |
| `tidy_data.txt` | 180 x 68 | step 5: the mean of each measurement per subject per activity |

Both are written with `write.table(..., row.names = FALSE)` and are read
back with:

```r
data <- read.table("tidy_data.txt", header = TRUE)
```

### Verification

The committed `tidy_data.txt` was checked to have 180 rows and 68 columns,
30 distinct subjects, 6 distinct activities, exactly 6 rows per subject, no
missing values, and all measurements within [-1, 1] (observed range
-0.9977 to 0.9745), consistent with the normalisation of the source data.
