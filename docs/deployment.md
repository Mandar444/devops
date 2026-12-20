# Deployment Guide

## Application
The project uses a Python Flask application.

## Process Management
The application runs as a systemd service named devopsapp.

## Reverse Proxy
Nginx listens on port 80 and forwards requests to Flask on port 5000.

## Health Check
Run:

curl http://localhost/health

Expected response:

{"status":"healthy"}

## Monitoring
Run:

./scripts/monitor.sh
