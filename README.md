# ClawdBot Automation (Clean Architecture)

This project automates job searching, analysis, and resume generation.

## Directory Structure

*   **`core/`**: Shared Python modules (scraper, excel manager, evaluators).
*   **`scrapper/`**: Scripts to run the job search.
*   **`ui/`**: 
    *   `frontend/`: React Dashboard to view and apply to jobs.
    *   `backend/`: FastAPI server for the dashboard and Resume Generator.
*   **`data/`**: Central storage for `jobs_master.xlsx`, `analysis/` (JSONs), and `resumes/` (PDFs).
*   **`config/`**: Configuration files (blacklists, prompts).

## How to Run

### 1. Run the Scraper
```bash
cd scrapper
python3 run_job_search.py
```

### 2. Run the Dashboard
**Backend (API)**
```bash
cd ui/backend
uvicorn main:app --reload --port 5001
```

**Frontend (React)**
```bash
cd ui/frontend
npm run dev
```

### 3. Generate Resumes
Resumes are generated via the Dashboard UI ("Generate Resume" button) and saved to `data/resumes`.
