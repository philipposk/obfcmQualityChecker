# Instructions for Creating Standalone Version with Visualizations

## Step 1: Copy Original Script
Copy paper_a_analysis/OBFCM_Data_Quality_Checker.R to:
  obfcmQualityChecker/OBFCM_Data_Quality_Checker_STANDALONE.R

## Step 2: Add Visualization Functions
Append the contents of R/visualizations.R to the standalone script.

## Step 3: Update Main Function
In the main() function, add options to generate visualizations:
  - Add visualization generation after quality checks
  - Include plots in HTML reports
  - Save figures to output directory

## Step 4: Test
Test the standalone version to ensure all visualizations work.
