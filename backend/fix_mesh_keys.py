import meshtastic.serial_interface
import time
import sys

PORTS = ["COM3", "COM4"]

def fix_device(port):
    print(f"\n--- Connecting to {port} ---")
    try:
        interface = meshtastic.serial_interface.SerialInterface(port)
        
        # Check current config
        print(f"Connected to {interface.myInfo.my_node_num}")
        
        # Access channels via localNode (Protobuf object)
        channels = interface.localNode.channels
        
        # Find or Create Channel 0
        ch0 = None
        for c in channels:
            if c.index == 0:
                ch0 = c
                break
        
        if not ch0:
            print("Channel 0 not found! Creating...")
            # Note: This might be tricky via raw protobuf without helper, 
            # but usually Ch0 always exists.
            return False

        print(f"Current Ch0 Settings: {ch0.settings}")

        # 1 = Default (AQ==)
        print("Setting Ch0 PSK to Default (AQ==)...")
        ch0.settings.psk = bytes([1]) 
        ch0.settings.name = "LongFast" 
        
        # Write back using the Node object, not the Interface object
        print("Writing to device...")
        interface.localNode.writeChannel(0)
        
        print("Written. Waiting for reconfig...")
        time.sleep(2)
        
        interface.close()
        print(f"--- {port} Done ---\n")
        return True
        
    except PermissionError:
        print(f"ERROR: {port} is LOCKED. Please close other terminals!")
        return False
    except Exception as e:
        print(f"ERROR on {port}: {e}")
        return False

def main():
    print("Fixing Encryption Keys on Mesh...")
    success_count = 0
    for p in PORTS:
        if fix_device(p):
            success_count += 1
            
    if success_count == len(PORTS):
        print("\nSUCCESS! Both devices updated. Try test again.")
    else:
        print("\nPARTIAL FAILURE. Please close all monitoring terminals and retry.")

if __name__ == "__main__":
    main()
