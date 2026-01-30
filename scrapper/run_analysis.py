#!/usr/bin/env python3
"""
AI Analysis Script
------------------
Iterates over jobs in jobs_master.xlsx, runs detailed AI analysis (Gemini),
and saves the results to data/analysis/ folder.
Updates the Excel file with the path to the analysis JSON.
"""

import os
import sys
import json
import pandas as pd
import time
from pathlib import Path
from dotenv import load_dotenv

# Add parent directory to path to import core
BASE_DIR = Path(__file__).resolve().parent
PROJECT_ROOT = BASE_DIR.parent
sys.path.append(str(PROJECT_ROOT))

# Imports
from core.gemini_flash_evaluator import GeminiFlashEvaluator
from core.simple_evaluator import SimpleEvaluator

def main():
    print("----------------------------------------------------------------")
    print("   🤖 AI JOB ANALYZER (Detailed Analysis)                       ")
    print("----------------------------------------------------------------")
    
    # 1. Configuration
    load_dotenv(PROJECT_ROOT / '.env')
    
    RESUME_PATH = os.getenv('RESUME_PATH')
    GEMINI_API_KEY = os.getenv('GEMINI_API_KEY')
    MASTER_FILE = PROJECT_ROOT / 'data/jobs_master.xlsx'
    ANALYSIS_DIR = PROJECT_ROOT / 'data/analysis'
    
    # 2. Validation
    if not RESUME_PATH or not os.path.exists(RESUME_PATH):
        print(f"[ERROR] Resume not found at configured path: {RESUME_PATH}")
        print("Please check your .env file and ensure RESUME_PATH is correct.")
        sys.exit(1)
        
    if not GEMINI_API_KEY:
        print("[ERROR] GEMINI_API_KEY not found in .env")
        sys.exit(1)
        
    if not MASTER_FILE.exists():
        print(f"[ERROR] Master Excel file not found: {MASTER_FILE}")
        print("Run the scraper first to fetch jobs.")
        sys.exit(1)
        
    ANALYSIS_DIR.mkdir(parents=True, exist_ok=True)
    
    print(f"[INFO] Resume: {Path(RESUME_PATH).name}")
    print(f"[INFO] Output: {ANALYSIS_DIR}")
    
    # 3. Initialize AI
    evaluator = GeminiFlashEvaluator(api_key=GEMINI_API_KEY)
    if not evaluator.load_resume(RESUME_PATH):
        print("[ERROR] Failed to load resume content.")
        sys.exit(1)
        
    # 4. Load Jobs
    df = pd.read_excel(MASTER_FILE, sheet_name=0)
    print(f"[INFO] Loaded {len(df)} jobs.")
    
    # Add Analysis columns if missing
    if 'Analysis_File' not in df.columns:
        df['Analysis_File'] = ''
    if 'Analysis_JSON' not in df.columns:
        df['Analysis_JSON'] = '' # Legacy column, kept for compatibility
        
    # 5. Filter for Jobs needing analysis
    # Criteria: Verdict is YES, but Analysis_File is empty/missing
    to_process = []
    
    for index, row in df.iterrows():
        # Only analyze jobs marked as 'YES' or with high scores?
        # User preference: Analyze everything that passed the simple filter (Verdict=YES)
        verdict = str(row.get('Verdict', '')).upper()
        analysis_path = str(row.get('Analysis_File', ''))
        
        should_process = False
        if verdict == 'YES':
             if not analysis_path or analysis_path == 'nan' or not os.path.exists(analysis_path):
                 should_process = True
                 
        if should_process:
            to_process.append(index)
            
    print(f"[INFO] Found {len(to_process)} jobs pending detailed analysis.")
    
    if notToProcess := len(to_process):
        proceed = input(f"Proceed with analyzing {notToProcess} jobs? (y/n): ")
        if proceed.lower() != 'y':
            print("Aborted.")
            sys.exit(0)
            
    # 6. Processing Loop
    processed_count = 0
    
    for index in to_process:
        row = df.iloc[index]
        company = str(row.get('Company', 'Unknown'))
        title = str(row.get('Title', 'Unknown'))
        desc = str(row.get('Job Description', ''))
        link = str(row.get('Link', ''))
        
        if len(desc) < 50:
            print(f"[{index}] Skipping {title} (Description too short)")
            continue
            
        # Filename generation
        safe_company = "".join([c for c in company if c.isalnum() or c in (' ', '_')]).strip().replace(' ', '_')
        safe_title = "".join([c for c in title if c.isalnum() or c in (' ', '_')]).strip().replace(' ', '_')
        filename = f"{index}_{safe_company}_{safe_title}.json"
        
        # Shorten filename if too long (filesystem limits)
        if len(filename) > 200:
             filename = f"{index}_{safe_company[:50]}_{safe_title[:50]}.json"
             
        output_path = ANALYSIS_DIR / filename
        
        print(f"[{index}] Analyzing: {title} @ {company}...")
        
        # Run Evaluation
        result = evaluator.evaluate(desc, company, title)
        
        if result.recruiter_verdict != 'Unknown':
             # Valid result
             processed_count += 1
             
             # Construct JSON Data
             json_data = {
                 'company': company,
                 'title': title,
                 'link': link,
                 'ats_score': result.ai_ats_score,
                 'recruiter_verdict': result.recruiter_verdict,
                 'recruiter_verdict_reason': result.recruiter_verdict_reason,
                 'missing_core_skills': result.missing_core_skills,
                 'missing_tools_frameworks': result.missing_tools_frameworks,
                 'resume_strengths': result.resume_strengths,
                 'gaps_and_improvements': result.gaps_and_improvements,
                 'suggested_resume_point_1': result.suggested_resume_point_1,
                 'suggested_resume_point_2': result.suggested_resume_point_2,
                 'sponsorship_possible': result.sponsorship_possible,
                 'tech_stack': {
                     "Missing Skills": result.missing_core_skills + result.missing_tools_frameworks,
                     "Concepts": result.missing_ml_ai_concepts
                 },
                 # Compatibility fields for Dashboard
                 'suggested_tech_stack': {
                      "Detected Gaps": result.missing_core_skills + result.missing_tools_frameworks + result.missing_ml_ai_concepts
                 },
                 'points': [
                     result.suggested_resume_point_1,
                     result.suggested_resume_point_2
                 ] 
             }
             
             # Save JSON
             with open(output_path, 'w', encoding='utf-8') as f:
                 json.dump(json_data, f, indent=2)
                 
             # Update DataFrame
             df.at[index, 'Analysis_File'] = str(output_path)
             
             # Also update stats in Excel for quick view?
             # df.at[index, 'Skill Score'] = result.ai_ats_score # Optional, overwrite keyword score with AI score?
             
             # Save Excel immediately (safety)
             df.to_excel(MASTER_FILE, index=False)
             
    print(f"\n[SUCCESS] Analyzed {processed_count} jobs.")
    print(f"Results saved to {ANALYSIS_DIR}")

if __name__ == "__main__":
    main()
