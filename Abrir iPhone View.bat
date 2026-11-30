@echo off
cd /d "%~dp0preview"
start "" "http://127.0.0.1:8787"
python -m http.server 8787 --bind 127.0.0.1
