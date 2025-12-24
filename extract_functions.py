#!/usr/bin/env python3
# Extract functions from original R script

import subprocess

original_script = "paper_a_analysis/OBFCM_Data_Quality_Checker.R"
package_dir = "obfcmQualityChecker/R"

# Function line ranges (will be determined by finding next function or end of file)
functions_info = {'install_if_missing': 38, 'is_compressed': 107, 'extract_file': 112, 'load_data': 136, 'map_column_names': 177, 'check_step1_cs_invalid': 236, 'check_step2_missing_rw_ec': 285, 'check_step3_missing_oem_model': 300, 'check_step4_rw_ec_zero': 326, 'check_step5_vfn_issue': 389, 'check_step6_physics_co2_fc': 434, 'check_step7_mileage_fc_inconsistency': 468, 'check_step8_eds_energy_violation': 504, 'check_additional_domain': 539, 'check_na_columns': 561, 'check_zero_columns': 572, 'check_constant_columns': 584, 'check_low_cardinality': 611, 'check_round_numbers': 644, 'check_repetitive_sequences': 689, 'check_benford_law': 737, 'check_manufacturer_patterns': 791, 'calculate_overrepresentation': 846, 'compare_flagged_vs_clean': 888, 'generate_markdown_report': 930, 'generate_html_report': 1022, 'get_column_selection': 1116, 'get_pattern_selection': 1176, 'main': 1211}
total_lines = 1353

# Read the original script
with open(original_script, 'r') as f:
    lines = f.readlines()

# Extract each function
for func_name, start_line in sorted(functions_info.items(), key=lambda x: x[1]):
    # Find end of function (next function or end of file)
    end_line = total_lines
    for next_func, next_line in functions_info.items():
        if next_line > start_line:
            end_line = min(end_line, next_line - 1)
            break
    
    func_code = ''.join(lines[start_line-1:end_line])
    print(f"Function {func_name}: lines {start_line}-{end_line}")
