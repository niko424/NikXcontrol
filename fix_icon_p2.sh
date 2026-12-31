#!/bin/bash
set -e
cd ~/nikxcontrol

git add .
git commit -m "compress icon 256px before base64"
git remote set-url origin https://github.com/niko424/NikXcontrol.git
git push -u origin main
echo "== DONE =="
