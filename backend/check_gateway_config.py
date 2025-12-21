import meshtastic.serial_interface
import sys

PORT = "COM3"

try:
    print(f"Connecting to {PORT}...")
    interface = meshtastic.serial_interface.SerialInterface(PORT)
    
    print(f"\nNode Info:")
    print(f"  ID: {interface.myInfo.my_node_num}")
    print(f"  Firmware: {interface.metadata.firmware_version}")
    
    print(f"\nChannels:")
    for ch_idx, ch in interface.channels.items():
        if ch.role == 0: # DISABLED
            continue
            
        print(f"  Channel {ch_idx}:")
        print(f"    Name: {ch.settings.name}")
        print(f"    PSK (Base64): {ch.settings.psk.hex()}") # Printing hex of the bytes
        # Standard Default PSK is usually just 01 (for AQ==)
        
    interface.close()
    
except Exception as e:
    print(f"Error: {e}")
