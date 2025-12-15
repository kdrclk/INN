# Cloud Bridge Deployment Guide (Oracle Cloud / VPS)

You can run `bridge.py` on Oracle Cloud's **Always Free Tier** (VM.Standard.E2.1.Micro or Ampere).
Since the Bridge acts as a **Client** (it connects *OUT* to HiveMQ and Firebase), you do **NOT** need to open any special ports (Ingress Rules) in the Oracle Cloud firewall, strictly speaking. This makes it very secure.

## 1. What You Need (Gereksinimler)
1.  **Oracle Cloud Account:** Active account.
2.  **Compute Instance:**
    *   **Image:** Ubuntu 22.04 (Recommended for ease of use) or Oracle Linux 8.
    *   **Shape:** VM.Standard.E2.1.Micro (Free) or VM.Standard.A1.Flex (Free, faster).
3.  **SSH Key:** You need the private key (.key or .pem) to connect to your server.
4.  **Files to Upload:**
    *   `bridge.py`
    *   `requirements.txt`
    *   `.env` (Make sure `MQTT_HOST`, `USER`, `PASS` and `FIREBASE` keys are correct!)
    *   `firebase-service-account.json`

## 2. Setup Steps (Kurulum)

### A. Connect to Server
Open your terminal (PowerShell or CMD on Windows) and SSH into your server:
```bash
ssh -i "path/to/your/key.key" ubuntu@YOUR_SERVER_IP
# Note: User is 'ubuntu' for Ubuntu, 'opc' for Oracle Linux.
```

### B. Update & Install Python
```bash
sudo apt update && sudo apt upgrade -y   # For Ubuntu
sudo apt install python3-pip python3-venv -y
```

### C. Upload Files
You can use **FileZilla** (SFTP) or `scp` command from your local PC to upload the 4 files to a folder like `/home/ubuntu/inn_bridge`.

**Using SCP (from your local PC):**
```bash
scp -i "key.key" backend/bridge.py backend/requirements.txt backend/.env backend/firebase-service-account.json ubuntu@YOUR_SERVER_IP:/home/ubuntu/
```

### D. Install Dependencies
On the server:
```bash
# Create a folder
mkdir inn_bridge
mv bridge.py requirements.txt .env firebase-service-account.json inn_bridge/
cd inn_bridge

# Install libraries
pip3 install -r requirements.txt
```

### E. Test Run
Run it once to see if it connects:
```bash
python3 bridge.py
```
You should see: `Connected to MQTT Broker`. Press `Ctrl+C` to stop.

## 3. Run in Background (7/24 Working)

To ensure it runs forever and restarts if the server reboots:

1.  **Create Service File:**
    ```bash
    sudo nano /etc/systemd/system/inn_bridge.service
    ```

2.  **Paste This (Edit User/Paths if needed):**
    ```ini
    [Unit]
    Description=INN IoT Bridge Service
    After=network.target

    [Service]
    User=ubuntu
    WorkingDirectory=/home/ubuntu/inn_bridge
    ExecStart=/usr/bin/python3 /home/ubuntu/inn_bridge/bridge.py
    Restart=always
    RestartSec=10

    [Install]
    WantedBy=multi-user.target
    ```
    *(Press `Ctrl+O` -> Enter -> `Ctrl+X` to save)*

3.  **Start Service:**
    ```bash
    sudo systemctl daemon-reload
    sudo systemctl enable inn_bridge
    sudo systemctl start inn_bridge
    ```

4.  **Check Logs:**
    ```bash
    sudo journalctl -u inn_bridge -f
    ```

## 4. Troubleshooting Oracle Cloud
*   **"Permission Denied" on upload:** Make sure you are uploading to `/home/ubuntu/` first. You probably don't have write access to `/opt` or `/var` directly.
*   **Timezone:** Run `sudo timedatectl set-timezone Europe/Istanbul` to make logs match your local time.
