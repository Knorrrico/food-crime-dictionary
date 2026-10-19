# main.R - runs the food crime pilot pipeline from the project root
# (open FoodCrime.Rproj, then source("Script/main.R"))

set.seed(2023)

# The raw news exports are not part of this repository.
# FALSE: start from data/foodcrime_articles.csv
# TRUE:  rebuild that file from the RTF exports in data/rtf
RUN_PARSING <- FALSE

dir.create("output", showWarnings = FALSE)

# Step 1: Parse raw files
if (RUN_PARSING) source("Script/parse_files.R")

# Step 2: Preprocess the CSV data
source("Script/preprocessing_csv.R")

# Step 3: Perform descriptive analysis
source("Script/descriptive_analysis.R")

# Step 4: Perform text mining (keyness, n-grams, topic modeling)
source("Script/text_mining.R")
