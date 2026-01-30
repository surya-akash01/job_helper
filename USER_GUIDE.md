# ClawdBot User Guide
## How to Customize for ANY Role

ClawdBot is designed to be flexible. You can change it from looking for "AI Engineers" to "Marketing Managers", "Accountants", or "React Developers" just by editing configuration files. **No coding required.**

### 1. Changing the Job Search (Roles)
To change what jobs the bot searches for, edit:
`config/search_config.json`

**Example:**
```json
[
  {
    "role_name": "Frontend Developer",
    "keywords": "(\"Frontend Developer\" OR \"React Developer\") AND (React OR Vue OR Angular)",
    "count": 20
  },
  {
    "role_name": "UI/UX Designer",
    "keywords": "\"UI Designer\" OR \"UX Designer\" OR \"Product Designer\"",
    "count": 15
  }
]
```
*   **role_name**: A label for this search (appears in logs).
*   **keywords**: The exact boolean query string used on LinkedIn. You can test these in the LinkedIn search bar first!
*   **count**: How many jobs to fetch for this role per run.

---

### 2. Updating Your Skills (Scoring)
The bot scores jobs based on how well they match *your* skills. To update this, edit:
`config/your_skills.txt`

*   List **one skill per line**.
*   Include variations (e.g., "React", "ReactJS", "React.js").
*   The more complete this list, the better the scoring accuracy.

**Example for a Marketer:**
```text
SEO
SEM
Google Analytics
Content Marketing
Copywriting
Social Media Management
HubSpot
...
```

---

### 3. Blocking Companies
To ignore jobs from specific companies (e.g., recruitment agencies or past employers), edit:
`config/company_blacklist.txt`

*   Add one company name per line.
*   The match is case-insensitive and partial (e.g., "CyberCoders" will block "CyberCoders Inc").

---

### 4. Customizing the Dashboard UI (Labels)
To change the labels in the sidebar (e.g., rename "Tech Stack" to "Skills" for non-tech roles), edit:
`config/ui_config.json`

**Example:**
```json
{
  "section_labels": {
    "tech_stack": "Core Competencies",
    "resume_points": "Achievements",
    "location": "Location"
  },
  "tech_stack_description": "Select skills from Suggested (Blue) to add to Your List (Green)."
}
```

---

### 5. Changing the AI Evaluator Persona
The AI evaluates jobs and generates resumes based on a persona. To change this (e.g., to a "Marketing Recruiter"), edit:
`config/prompts.md`

*   Look for the section defining the **Persona**.
*   Change "You are an expert AI Recruiter..." to "You are an expert Marketing Recruiter...".
*   Adjust the evaluation criteria instructions if needed.

---

### 5. Resume Templates
The resume generator uses a LaTeX template located at:
`data/templates/overleaf.txt`

*   This is a LaTeX file. You can replace it with any valid LaTeX resume template.
*   Ensure the variable placeholders (like location, technical skills sections) in the python script (`ui/backend/resume_generator.py`) match your new template structure if you make drastic changes. *Note: Changing the template structure might require small code updates.*

---

### 6. Automating Daily Runs
You can make the bot run automatically every day (default: 9:00 AM) without opening your terminal.

**To Enable:**
1.  Run the setup script:
    ```bash
    ./setup_automation.sh
    ```
2.  That's it! It will now run in the background.

**To Checking Logs:**
If you want to see if it ran successfully, check the log file:
`scrapper/automation.log`

**To Disable:**
Read the instructions outputted by the setup script (usually involves `launchctl bootout ...`).
