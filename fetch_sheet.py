#!/usr/bin/env python3
"""Download the "Grocery Extract" tab of the FnV Availability data sheet and save each day it holds
as data/daily/Grocery_YYYY-MM-DD.csv.gz (only days we don't have yet, or that now have more rows).

The sheet must be readable without signing in: in Google Sheets use Share -> General access ->
"Anyone with the link" (Viewer), or File -> Share -> Publish to web (CSV). To use another link,
put it in config/sheet_csv_url.txt. Writes new=true/false to $GITHUB_OUTPUT when run on GitHub."""
import os, sys, io, urllib.request
import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
SHEET_ID, GID, TAB = '1udNypX49MVZS5trjqhxuil7rbxkOM9RTvZ0nXJLNyOY', '934972477', 'Grocery%20Extract'
cfg = os.path.join(HERE, 'config', 'sheet_csv_url.txt')
out_flag = os.environ.get('GITHUB_OUTPUT')

def flag(v):
    if out_flag:
        with open(out_flag, 'a') as f: f.write(f'new={v}\n')

urls = []
if os.path.exists(cfg) and open(cfg).read().strip():
    urls.append(open(cfg).read().strip().split()[0])
urls += [f'https://docs.google.com/spreadsheets/d/{SHEET_ID}/export?format=csv&gid={GID}',
         f'https://docs.google.com/spreadsheets/d/{SHEET_ID}/gviz/tq?tqx=out:csv&sheet={TAB}']

df = None
for url in urls:
    try:
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        raw = urllib.request.urlopen(req, timeout=180).read().decode('utf-8-sig')
        if raw.lstrip().startswith('<'):
            print('Sheet asked for a sign-in (not shared "Anyone with the link"):', url[:80]); continue
        d = pd.read_csv(io.StringIO(raw), index_col=False, low_memory=False, dtype=str)
        d.columns = [str(c).strip() for c in d.columns]
        d.columns = [c if c.lower() not in ('outlet_id', 'dt', 'ksin') else c.lower() for c in d.columns]
        if {'outlet_id', 'dt', 'ksin', 'total_sku_hours', 'total_store_hrs'} <= set(d.columns) and len(d):
            df = d; print(f'Read {len(d):,} rows from', url[:80]); break
        print('Not the Grocery Extract layout:', d.columns.tolist()[:8])
    except Exception as e:
        print('Could not read', url[:80], '-', e)
if df is None:
    print('No sheet data - dashboard will be rebuilt from the files already in data/'); flag('false'); sys.exit(0)

df = df[df['outlet_id'].astype(str).str.strip().ne('') & df['outlet_id'].notna()]
x = df['dt'].astype(str).str.strip()
dt_ = pd.to_datetime(x, format='%Y-%m-%d', errors='coerce')
for f in ('%m/%d/%Y', '%d-%b-%y', '%d/%m/%Y'):
    m = dt_.isna()
    if m.any(): dt_[m] = pd.to_datetime(x[m], format=f, errors='coerce')
df['dt'] = dt_.dt.strftime('%Y-%m-%d')
df = df.dropna(subset=['dt'])
df = df[df['dt'] >= '2020-01-01']
if df.empty:
    print('No valid dated rows in the sheet'); flag('false'); sys.exit(0)
os.makedirs(os.path.join(HERE, 'data', 'daily'), exist_ok=True)

saved = []
for day, part in sorted(df.groupby('dt')):
    path = os.path.join(HERE, 'data', 'daily', f'Grocery_{day}.csv.gz')
    if os.path.exists(path) and len(pd.read_csv(path, usecols=[0], low_memory=False)) >= len(part):
        print(f'{day} already saved ({len(part):,} rows)'); continue
    part.to_csv(path, index=False, compression='gzip'); saved.append(day)
    print(f'Saved {path} ({len(part):,} rows)')
    if os.environ.get('SAVE_PLAIN_CSV'):        # PC backup: also keep an Excel-friendly copy in data/
        plain = os.path.join(HERE, 'data', f'Grocery_{day}.csv')
        part.to_csv(plain, index=False, encoding='utf-8-sig'); print('Backup copy', plain)
flag('true' if saved else 'false')
