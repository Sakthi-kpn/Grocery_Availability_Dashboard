#!/usr/bin/env python3
"""Turn data.json into the dashboard pages.

  python make_dashboard.py          -> Grocery_Availability_Dashboard.html (data built in; double-click to open)
  python make_dashboard.py --site   -> index.html (the GitHub Pages page; reads data.json)
"""
import os, sys, base64

HERE = os.path.dirname(os.path.abspath(__file__))
p = lambda *a: os.path.join(HERE, *a)

tpl = open(p('dashboard_template.html'), encoding='utf-8').read()
logo = base64.b64encode(open(p('assets', 'kpn_logo.jpeg'), 'rb').read()).decode()
page = tpl.replace('__LOGO__', logo)

def write(name, text):
    tmp = p(name + '.tmp')
    with open(tmp, 'w', encoding='utf-8') as f: f.write(text)
    os.replace(tmp, p(name))          # swap in one step so an open browser never reads half a file
    print('Wrote', name)

if '--site' in sys.argv:
    write('index.html', page)
else:
    data = open(p('data.json'), encoding='utf-8').read().replace('</', '<\\/')
    write('Grocery_Availability_Dashboard.html', page.replace('/*__EMBED__*/', 'window.__DATA__=' + data + ';'))
