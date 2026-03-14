#!/bin/bash
# PocketBase TSE Bootcamp Installer v1.0
# Warning: This script is "buggy" by design.

echo "--- Starting PocketBase Installation ---"

# 1. Download Binary
PB_VERSION="0.22.0"
curl -L -o /tmp/pb.zip https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/pocketbase_${PB_VERSION}_linux_amd64.zip
apt-get install unzip -y > /dev/null
unzip -o /tmp/pb.zip -d /usr/local/bin/ > /dev/null

# 2. Create Service
cat <<EOF > /etc/systemd/system/pocketbase.service
[Unit]
Description=PocketBase Service
After=network.target

[Service]
Type=simple
User=appuser
Group=appuser
WorkingDirectory=/var/lib/pocketbase
ExecStart=/usr/local/bin/pocketbase serve --http="0.0.0.0:8090"
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# 3. Create Data Directory
mkdir -p /var/lib/pocketbase

# --- THE SABOTAGE (The "Support" Challenge) ---
# 1. Binary is not executable
chmod 400 /usr/local/bin/pocketbase

# 2. Data directory owned by root, but service runs as appuser
chown root:root /var/lib/pocketbase
chmod 700 /var/lib/pocketbase

# 3. Missing the 'appuser' (Script doesn't check if user exists)
# (If they didn't do Module 1, this service will fail instantly)

systemctl daemon-reload
systemctl enable pocketbase
systemctl start pocketbase

echo "--- Script Finished ---"
echo "Check service status: systemctl status pocketbase"
