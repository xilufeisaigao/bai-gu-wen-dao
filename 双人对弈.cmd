@echo off
cd /d "%~dp0"
start "" http://127.0.0.1:6198
node duel/server.cjs 6198
