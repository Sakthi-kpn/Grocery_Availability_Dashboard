# Grocery Availability Dashboard

Live page: https://sakthi-kpn.github.io/Grocery_Availability_Dashboard/

Opens with the KPN logo, then shows the latest day and month to date. Pick any month at the top
(November, December, …); the "Month on month" card compares them. The page checks for new data every
30 minutes and reloads itself when GitHub has published a refresh.

## Daily backup + refresh (same link)
- **11:00 AM IST, office PC** – `daily_backup.bat` (schedule it once with `setup_daily_backup.bat`):
  takes the latest from GitHub, reads the "Grocery Extract" tab of the *FnV Availability data* sheet,
  saves the day as `data/Grocery_YYYY-MM-DD.csv` (Excel copy, stays on the PC) and
  `data/daily/Grocery_YYYY-MM-DD.csv.gz`, pushes it to GitHub and rebuilds
  `Grocery_Availability_Dashboard.html` locally. If the PC is off at 11, it runs at the next log-on. Log: `backup.log`.
- **GitHub** – the push starts `.github/workflows/refresh.yml`, which rebuilds `data.json` + `index.html`
  and republishes the link in ~2 minutes. It also runs by itself at 11:45 AM and 3:30 PM IST in case the
  PC was off (only does something when a new day is found).
- The sheet must be readable without a sign-in: either Share → "Anyone with the link – Viewer", or
  File → Share → Publish to web → *Grocery Extract* → CSV and paste that link into `config/sheet_csv_url.txt`.
- `refresh_dashboard.bat` – just take the latest from GitHub and rebuild the local HTML (no sheet read).
- Stores, class and cluster manager: `config/stores.csv`. Marketing scheme items are excluded.
- Design: `dashboard_template.html`; logo: `assets/kpn_logo.jpeg`.
