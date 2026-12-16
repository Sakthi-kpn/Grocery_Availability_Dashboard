# Grocery Availability Dashboard

Live page: https://sakthi-kpn.github.io/Grocery_Availability_Dashboard/

Opens with the KPN logo, then shows the latest day and month to date. Pick any month at the top
(November, December, …); the "Month on month" card compares them. The page checks for new data every
30 minutes and reloads itself when GitHub has published a refresh.

## How it refreshes (same link, no action needed)
GitHub Actions (`.github/workflows/refresh.yml`) runs at 8:30 AM, 10:30 AM, 12:30 PM and 3:30 PM IST:
1. `fetch_sheet.py` reads the "Grocery Extract" tab of the *FnV Availability data* Google Sheet and saves
   each new day as `data/daily/Grocery_YYYY-MM-DD.csv.gz`. The sheet must be shared
   "Anyone with the link – Viewer" (or published to web; a link can go in `config/sheet_csv_url.txt`).
2. `build_data.py` combines every file in `data/` into `data.json` (one block per month).
3. `make_dashboard.py --site` rebuilds `index.html`; the changes are pushed and Pages republishes.
Run it by hand: GitHub → Actions → Refresh dashboard → Run workflow.

A missed day is picked up as long as it is still in the sheet. Manual exports can be added as
`data/daily/Grocery_YYYY-MM-DD.csv.gz` (or any .csv) and pushed; that triggers a rebuild too.

## On this PC
- `refresh_dashboard.bat` pulls the latest from GitHub and rebuilds `Grocery_Availability_Dashboard.html`
  (data built in, double-click to open). `setup_auto_refresh.bat` schedules it daily at 9:30 AM / 12:30 PM.
- Stores, class and cluster manager: `config/stores.csv`. Marketing scheme items are excluded.
- Design: `dashboard_template.html`; logo: `assets/kpn_logo.jpeg`.
