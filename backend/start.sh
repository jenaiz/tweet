#!/bin/bash
cd /Users/jenaiz/projects/tweet/backend
./venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8000 "$@"
