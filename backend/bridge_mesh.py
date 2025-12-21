import meshtastic.serial_interface
from pubsub import pub
import time
import sys
import firebase_admin
from firebase_admin import credentials, db
import threading
import json
import requests

import os

# Configuration
SERIAL_PORT = "COM3" # Heltec Gateway
PORT_AUTOMATION_APP = 64

# Firebase Config
FIREBASE_URL = 'https://inn-project-default-rtdb.firebaseio.com/'
CRED_PATH = os.path.join(os.path.dirname(__file__), "firebase.json")

interface = None
known_nodes = {} # Map nodeNum to NodeId info

# Initialize Firebase
firebase_app = None
if not firebase_admin._apps:
    try:
        if os.path.exists(CRED_PATH):
            cred = credentials.Certificate(CRED_PATH)
            firebase_app = firebase_admin.initialize_app(cred, {'databaseURL': FIREBASE_URL})
            print("[INIT] Firebase Connected")
        else:
            print("[WARN] serviceAccountKey.json not found. Running in MESH ONLY mode.")
    except Exception as e:
        print(f"[ERROR] Firebase Init Failed: {e}. Running in MESH ONLY mode.")

def log_system(level, msg):
    print(f"[{level}] {msg}")
    # Optional: Push to MQTT or Firebase logs

def onReceive(packet, interface):
    """Callback for received Meshtastic packets."""
    try:
        if 'decoded' not in packet: return
        decoded = packet['decoded']
        
        # Filter for our Automation Port
        if decoded.get('portnum') != PORT_AUTOMATION_APP:
            return
            
        payload = decoded.get('payload') # Bytes
        sender = packet.get('fromId') # String (e.g., !1234abcd)
        sender_int = packet.get('from') # Int
        
        if not payload or len(payload) < 2: return
        
        channel = payload[0]
        data_type = payload[1]
        
        print(f"[MESH] Recv from {sender} Ch:{channel} Type:0x{data_type:02X} Len:{len(payload)}")
        
        if not firebase_app:
            print(f"  > [Offline] Skipped Firebase Update for {sender}")
            return

        # Construct Firebase ID: cihaz_NODE_CHANNEL
        # We use sender (NodeId) as the device identifier.
        # Clean NodeId (remove '!')
        node_id_clean = sender.replace('!', '')
        firebase_dev_id = f"cihaz_{node_id_clean}_{channel:02X}" 
        
        ref = db.reference(f'sistem_durum/nodes/{node_id_clean}/sensorler/{channel}')
        
        update_payload = {"son_guncelleme": int(time.time() * 1000)}
        
        if data_type == 0x01: # Sensor Report
            if len(payload) >= 4:
                val = (payload[2] << 8) | payload[3]
                update_payload["deger"] = val
                log_system("INFO", f"Sensor {node_id_clean}:{channel} = {val}")
                
        elif data_type == 0x02: # Actuator ACK
            if len(payload) >= 3:
                val = payload[2]
                update_payload["durum"] = val
                log_system("INFO", f"Relay {node_id_clean}:{channel} = {val}")
                
                # Check for pending commands to mark completed
                check_pending_commands(node_id_clean, channel, val)
                
        ref.update(update_payload)
        
    except Exception as e:
        print(f"[ERROR] Parsing Packet: {e}")

def check_pending_commands(node_id, channel, current_val):
    """Check if a pending command matches the current state and mark it completed."""
    # This is a simplification. Ideally check command ID.
    pass 

def onConnection(interface, topic=pub.AUTO_TOPIC):
    print(f"[MESH] Connected to Radio: {interface.myInfo.my_node_num}")

def send_mesh_command(target_node_int, channel, value):
    """Send Set Command (0xF2) to Mesh Node."""
    global interface
    if not interface: return
    
    # Payload: [Channel] [Cmd] [Val]
    # Payload: [Channel] [Cmd] [Val]
    payload = bytes([channel, 0xF2, value])
    
    print(f"[MESH] Sending to {target_node_int}: {payload.hex()}")
    
    interface.sendData(
        payload, 
        destinationId=target_node_int, 
        portNum=PORT_AUTOMATION_APP, 
        wantAck=True
    )

def firebase_listener():
    """Listen for new commands in Firebase (Polling for simplicity in this MVP)."""
    # In production, use SSE or proper listener.
    # Here we scan 'komutlar_kuyrugu' or device 'durum' fields.
    
    # For this MVP, we will watch a specific test path or just wait for events.
    # Let's verify MESH connectivity first.
    pass

def main():
    global interface
    print("Starting Meshtastic Automation Bridge...")
    
    pub.subscribe(onReceive, "meshtastic.receive.data")
    pub.subscribe(onConnection, "meshtastic.connection.established")
    
    try:
        # Connect to Hardware
        interface = meshtastic.serial_interface.SerialInterface(SERIAL_PORT)
        
        while True:
            time.sleep(1)
            # Placeholder for polling Pending Commands
            
    except PermissionError:
        print(f"[FATAL] Access Denied to {SERIAL_PORT}.")
        print("AHINT: Another application (likely VS Code Serial Monitor) is using this port.")
        print("      Please CLOSE all other terminals/monitors using COM3 and try again.")
        sys.exit(1)
    except Exception as e:
        print(f"[FATAL] Connection failed: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
