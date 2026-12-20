#!/bin/bash
set -e

echo "Starting DevOps setup..."

# Project location
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEPLOY_USER="$(id -un)"
SERVICE_USER="devopsapp"

# Check application file
if [ ! -f "$PROJECT_DIR/app/app.py" ]; then
    echo "Error: app/app.py not found."
    exit 1
fi

# Install required packages
sudo apt update
sudo apt install -y python3 python3-venv python3-pip nginx ufw openssh-server

# Create service user
if ! id "$SERVICE_USER" >/dev/null 2>&1; then
    sudo useradd --system --no-create-home --shell /usr/sbin/nologin "$SERVICE_USER"
fi

# Configure Python environment
cd "$PROJECT_DIR/app"
python3 -m venv venv
./venv/bin/pip install flask

# Configure project permissions
sudo chmod 711 "$HOME"
sudo chown -R "$DEPLOY_USER:$SERVICE_USER" "$PROJECT_DIR"
sudo chmod -R g+rX "$PROJECT_DIR"

# Create systemd service
sudo tee /etc/systemd/system/devopsapp.service > /dev/null <<EOF
[Unit]
Description=DevOps Flask Application
After=network.target

[Service]
User=$SERVICE_USER
Group=$SERVICE_USER
EnvironmentFile=$PROJECT_DIR/config/app.env
WorkingDirectory=$PROJECT_DIR/app
ExecStart=$PROJECT_DIR/app/venv/bin/python app.py
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# Configure Nginx
sudo tee /etc/nginx/sites-available/devopsapp > /dev/null <<'EOF'
server {
    listen 80;
    server_name localhost;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF

sudo ln -sf /etc/nginx/sites-available/devopsapp /etc/nginx/sites-enabled/devopsapp
sudo rm -f /etc/nginx/sites-enabled/default

# Configure firewall
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

# Start services
sudo nginx -t
sudo systemctl daemon-reload
sudo systemctl enable --now devopsapp
sudo systemctl enable --now nginx
sudo systemctl enable --now ssh

echo "DevOps setup completed successfully!"
