# Troubleshooting Report

## Issue: Application Service Failed to Start

### Problem
The systemd service initially failed because the service user
could not access the project directory.

### Error
The service reported a CHDIR error.

### Cause
The service user did not have permission to traverse
the user's home directory.

### Solution
Updated the home directory permissions:

sudo chmod 711 /home/mandar

### Verification
Checked the service:

sudo systemctl status devopsapp

The service started successfully.

Also verified the application:

curl http://localhost/health

Expected response:

{"status":"healthy"}
