<div align="center">

# 🎓 Campus Connect

**A student examination and results portal built with PHP, MySQL and vanilla JavaScript.**

Students sign in to see their annual report card. Teachers sign in to record and update marks.

![PHP](https://img.shields.io/badge/PHP-7.4%2B-777BB4?logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-5.7%2B-4479A1?logo=mysql&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-Vanilla-F7DF1E?logo=javascript&logoColor=black)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?logo=css3&logoColor=white)

[UI preview](https://safinaaryan.github.io/campusconnect/) · [Report a bug](https://github.com/safinaaryan/campusconnect/issues) · [Request a feature](https://github.com/safinaaryan/campusconnect/issues)

</div>

---

## Contents

- [About](#about)
- [Features](#features)
- [Tech stack](#tech-stack)
- [Getting started](#getting-started)
- [Demo accounts](#demo-accounts)
- [How results are calculated](#how-results-are-calculated)
- [Project structure](#project-structure)
- [API endpoints](#api-endpoints)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Author](#author)

## About

Schools often manage exam results in spreadsheets and paper report cards. Campus Connect puts that process online with two portals in one page:

- **Student portal:** a student signs in with their ID and sees a full report card: marks per subject, total, percentage, final grade and overall pass/fail.
- **Teacher portal:** a teacher signs in and records marks for any student and subject. New students and subjects are created automatically the first time they are used.

<!--
## Screenshots
Add images to a /docs folder and uncomment:

| Sign in | Report card | Record marks |
|---|---|---|
| ![Sign in](docs/login.png) | ![Report card](docs/report.png) | ![Record marks](docs/teacher.png) |
-->

## Features

**For students**
- Sign in with Student ID and password
- Report card with total marks, percentage, final grade (A+ to F) and an overall Passed/Failed result
- Subject-by-subject table with pass/fail status, colour-coded grades and failed marks highlighted
- Animated progress bar for the overall percentage
- Print-friendly report layout (use your browser's print / Save as PDF)

**For teachers**
- Separate sign-in for teaching staff
- Record or update marks per student, subject and exam year (existing entries are updated, not duplicated)
- Student details stay filled in after saving, so entering several subjects for one student is quick
- Unknown student IDs and subject codes are added to the database automatically

**Across the app**
- Live password-match check and clear, specific error messages
- Press <kbd>Enter</kbd> to submit any form; buttons show a loading state while the server responds
- Single-page navigation with no page reloads
- Responsive from phones to desktops, keyboard accessible, and respects reduced-motion settings
- Prepared statements on every database query to prevent SQL injection

## Tech stack

| Layer | Technology |
|---|---|
| Front end | HTML5, CSS3 (custom properties, grid, flexbox), vanilla JavaScript (Fetch API) |
| Back end | PHP with MySQLi (procedural, prepared statements) |
| Database | MySQL / MariaDB |
| Fonts | Merriweather and Source Sans 3 (Google Fonts) |

No frameworks, no build step and no npm packages.

## Getting started

### Prerequisites

- A local PHP + MySQL server such as [XAMPP](https://www.apachefriends.org/), WAMP, MAMP or Laragon
- PHP 7.4 or newer with the `mysqli` extension (enabled by default in XAMPP)

### Installation

1. **Clone the repository** into your server's web root (for XAMPP that's `htdocs`):
   ```bash
   cd C:/xampp/htdocs
   git clone https://github.com/safinaaryan/campusconnect.git
   ```
2. **Start Apache and MySQL** from the XAMPP control panel.
3. **Create the database.** Open [phpMyAdmin](http://localhost/phpmyadmin), go to the *Import* tab and import `database.sql`. This creates the `student_portal` database with 20 sample students, 8 subjects and 3 teachers.
4. **Check the database settings** in `config.php`. The defaults match a fresh XAMPP install:
   ```php
   define('DB_HOST', 'localhost');
   define('DB_USER', 'root');
   define('DB_PASS', '');
   define('DB_NAME', 'student_portal');
   ```
5. **Open the app** at [http://localhost/campusconnect/](http://localhost/campusconnect/).

> **Note:** GitHub Pages only serves static files, so the [UI preview](https://safinaaryan.github.io/campusconnect/) shows the interface but cannot sign you in. Run the project locally (or on any PHP host) to use it fully.

## Demo accounts

All sample passwords are in `database.sql`.

| Role | ID | Password | What you'll see |
|---|---|---|---|
| Student | `STU001` | `pass1234` | Top performer, all subjects passed |
| Student | `STU002` | `pass1234` | Average performer, passed |
| Student | `STU003` | `pass1234` | Failed Mathematics, overall result Failed |
| Teacher | `TCH001` | `teach1234` | Teacher portal (Mr. Abdul Karim) |

Students `STU004` to `STU020` and teachers `TCH002`, `TCH003` are also available.

## How results are calculated

A student **passes** only if they reach the pass mark (33 by default) in **every** subject. The final grade comes from the overall percentage:

| Percentage | Grade |
|---|---|
| 80 – 100 | A+ |
| 70 – 79 | A |
| 60 – 69 | B+ |
| 50 – 59 | B |
| 40 – 49 | C |
| 33 – 39 | D |
| 0 – 32 | F |

## Project structure

```
campusconnect/
├── index.html          # Single page: sign-in, report card and teacher portal
├── style.css           # All styles (design tokens, layout, responsive, print)
├── script.js           # Navigation, form handling, report rendering
├── config.php          # Database connection settings
├── login.php           # Student sign-in + result calculation
├── teacher_login.php   # Teacher sign-in
├── submit_marks.php    # Insert or update marks
├── database.sql        # Schema and sample data
└── .github/workflows/
    └── static.yml      # Deploys the front end to GitHub Pages
```

### Database schema

| Table | Purpose |
|---|---|
| `students` | Student ID, name, class, section, password |
| `teachers` | Teacher ID, name, department, password |
| `subjects` | Subject code, name, full marks, pass marks |
| `exam_results` | Marks and grade per student, subject and year (unique per combination) |

## API endpoints

All endpoints accept `POST` form data and return JSON.

| Endpoint | Fields | Returns |
|---|---|---|
| `login.php` | `student_id`, `password`, `confirm_password` | Student info, subject results, totals, percentage, grade |
| `teacher_login.php` | `teacher_id`, `password`, `confirm_password` | Teacher ID and name |
| `submit_marks.php` | `student_id`, `student_name`, `student_class`, `subject_code`, `marks_obtained`, `grade`, `exam_year` | Success or error message |

## Roadmap

This is a learning project. Before using it with real student data, these are the next steps:

- [ ] Hash passwords with `password_hash()` / `password_verify()` instead of storing plain text
- [ ] Add PHP sessions so only a signed-in teacher can call `submit_marks.php`
- [ ] Restrict `Access-Control-Allow-Origin` instead of allowing all origins
- [ ] Let students choose the exam year (results are currently shown for all years together)
- [ ] Move database credentials to environment variables
- [ ] Bulk mark upload from CSV for teachers

## Contributing

Contributions are welcome.

1. Fork the repository
2. Create a branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m "Add your feature"`
4. Push the branch: `git push origin feature/your-feature`
5. Open a pull request

## Author

**[@safinaaryan](https://github.com/safinaaryan)**

If this project helped you, consider giving it a ⭐ on GitHub.
