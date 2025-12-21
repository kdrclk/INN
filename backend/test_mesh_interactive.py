import meshtastic.serial_interface
from pubsub import pub
import time
import sys
import threading

# Configuration
SERIAL_PORT = "COM3" # Heltec Gateway
PORT_AUTOMATION_APP = 64

interface = None

def onReceive(packet, interface):
    try:
        if 'decoded' not in packet: return
        decoded = packet['decoded']
        if decoded.get('portnum') != PORT_AUTOMATION_APP: return
            
        payload = decoded.get('payload')
        sender = packet.get('fromId')
        
        if not payload: return
        
        print(f"\n[RECEIVED] From: {sender} | Data: {payload.hex()}")
        if len(payload) >= 4 and payload[1] == 0x01:
             val = (payload[2] << 8) | payload[3]
             print(f"   >>> SENSOR REPORT: Value = {val}")
        elif len(payload) >= 3 and payload[1] == 0x02:
             print(f"   >>> ACK: Channel {payload[0]} is now {payload[2]}")
             
    except Exception as e:
        print(f"Error parsing: {e}")

def send_command(target_id, channel, value):
    global interface
    if not interface: return
    
    print(f"Sending to {target_id}: Ch{channel} -> {value}")
    # Payload: [Channel] [Cmd=0xF2] [Val]
    # We use 0xF2 (SET) or 0x02 (Same in our logic)
    # Payload: [Channel] [Cmd=0xF2] [Val]
    # We use 0xF2 (SET) or 0x02 (Same in our logic)
    payload = bytes([int(channel), 0xF2, int(value)])
    
    try:
        interface.sendData(
            payload, 
            destinationId=target_id, 
            portNum=PORT_AUTOMATION_APP, 
            wantAck=True
        )
        print("Command Sent!")
    except Exception as e:
        print(f"Send Failed: {e}")

def input_loop():
    print("\n" + "="*40)
    print("--- INTERACTIVE MESH TEST ---")
    print("1. Wait for a '[RECEIVED]' message to see your Node ID (e.g., !12ab34cd).")
    print("2. Send command format: <NodeID> <Channel> <Value>")
    print("   Example: !12ab34cd 5 1   (Turn ON relay on channel 5)")
    print("   Example: !12ab34cd 5 0   (Turn OFF relay on channel 5)")
    print("="*40 + "\n")
    
    while True:
        try:
            user_input = input("CMD > ").strip()
            if not user_input: continue
            
            parts = user_input.split()
            if len(parts) == 3:
                # Part 0 can be !ID or just ID, Meshtastic handle '!' usually fine or we strip it if needed, 
                # but sendData destinationId expects string ID or int. String with '!' works in CLI usually.
                send_command(parts[0], parts[1], parts[2])
            else:
                print("Invalid format. Use: <NodeID> <Ch> <Val>")
        except Exception as e:
            print(f"Input Error: {e}")

def main():
    global interface
    try:
        pub.subscribe(onReceive, "meshtastic.receive.data")
        
        print(f"Connecting to Gateway on {SERIAL_PORT}...")
        interface = meshtastic.serial_interface.SerialInterface(SERIAL_PORT)
        print("Connected! Listening for Mesh Traffic...")
        
        # Start input thread
        t = threading.Thread(target=input_loop)
        t.daemon = True
        t.start()
        
        while True:
            time.sleep(1)
            
    except PermissionError:
        print(f"[FATAL] {SERIAL_PORT} is locked! Close VS Code Serial Monitor or other scripts.")
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    main()
