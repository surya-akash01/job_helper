# 🚀 Welcome to Job Helper!

Your personal AI-powered assistant for finding jobs, analyzing fit, and creating custom resumes.

## 🏁 Phase 1: Installation (One-Time Setup)

If you just downloaded this tool, follow these steps to get it running.

### 1. Prerequisites
Ensure you have the following installed on your Mac:
*   **Python 3.10+**
*   **Node.js & npm** (For the Dashboard)
*   **Google Chrome** (For scraping)

### 2. Install Dependencies (The Easy Way)
Open your terminal in this folder (`job_helper`) and run:

```bash
# Make the setup script executable (first time only)
chmod +x setup.sh

# Run the one-click setup
./setup.sh
```

This script will:
*   Create a Python virtual environment
*   Install all Python libraries
*   Install the frontend dashboard
*   Create your `.env` file (if missing)

### 3. Environment Setup
1.  Open `.env` and verify your `CHROME_PATH` (the setup script created this for you).
1.  Copy the example config:
    ```bash
    cp .env.example .env
    ```
2.  Open `.env` and verify your `CHROME_PATH`.

### 4. First Run (Important!)
Since this is a fresh installation, you won't be logged in.
1.  Run the scraper manually:
    ```bash
    python3 scrapper/run_job_search.py
    ```
2.  A Browser window will open. **Log in to LinkedIn manually**.
3.  Once logged in, the tool will save your session to the `chrome_session` folder.
4.  You never have to log in again!

---

## 🛠 Phase 2: Configuration (Make it YOURS)

This tool is 100% customizable. You don't need to write code—just edit these text files in the `config/` folder.

### 1. Define Your Target Job (`config/search_config.json`)
Tell the bot what roles to search for.
```json
[
  {
    "role_name": "Marketing Manager",
    "keywords": "\"Marketing Manager\" AND \"SaaS\" NOT (Senior)",
    "count": 40
  }
]
```

### 2. Add Your Skills (`config/your_skills.txt`)
List your skills (one per line). The bot uses this to score jobs.
```text
Strategic Planning
Content Marketing
Google Analytics
...
```

### 3. Customize the Dashboard (`config/ui_config.json`)
Rename the dashboard sections to match your industry.
```json
{
  "section_labels": {
    "tech_stack": "Core Competencies",  <-- Change "Tech Stack" to whatever fits you!
    "resume_points": "Key Achievements"
  }
}
```

---

## 🚀 Phase 3: Running the Tool

You have two ways to use Job Helper.

### Option A: The "Set it and Forget it" Mode (Recommended)
This installs a background agent that runs the search **every morning at 9:00 AM** automatically.

1.  Run the setup script:
    ```bash
    ./setup_automation.sh
    ```
2.  That's it! Your jobs will collect in the background.

### Option B: The "Maverick" Mode (Manual)
Run the search whenever you want:

```bash
# Run the scraper
python3 scrapper/run_job_search.py
```

---

## 💻 Phase 4: Using the Dashboard

When you want to view jobs and generate resumes:

1.  **Start the Backend (API)**:
    ```bash
    cd ui/backend
    python3 main.py
    ```

2.  **Start the Frontend (UI)**:
    *(Open a new terminal tab)*
    ```bash
    cd ui/frontend
    npm run dev
    ```

3.  Open your browser to: **http://localhost:5173**
    *   **Filter** jobs by role, score, or "New".
    *   **Edit** your resume points in the sidebar.
    *   **Click "Generate Resume"** to get a custom PDF tailored to that job description.

---

## ❓ Need Help?
Check `USER_GUIDE.md` for advanced details on:
*   Blocking specific companies.
*   Changing the AI Persona (e.g., from "Recruiter" to "Hiring Manager").
*   Editing the specific Resume Templates.
