
import meshtastic
import meshtastic.serial_interface
from pubsub import pub
import time
import sys

# Configuration
GATEWAY_PORT = "COM3"  # Port of the Device we are connected to (Gateway)
HELTEC_NODE_ID = None  # Will ask user or use broadcast

def onReceive(packet, interface):
    try:
        if 'decoded' in packet:
            decoded = packet['decoded']
            # print(f"Raw Packet: {decoded}") # Debug
            
            # Check for Automation ACK (Port 64 or 'SERIAL_APP' alias)
            if decoded.get('portnum') == 'SERIAL_APP' or decoded.get('portnum') == 'AUTOMATION_APP' or decoded.get('portnum') == 64:
                payload = decoded.get('payload', b'')
                if len(payload) == 3 and payload[1] == 0xF2: # F2 is ACK? No, code sends 0x02 as Command in ACK? 
                   # Wait, code sends: bytes[1] = 0x02;
                   pass

                # Code Logic:
                # p->decoded.payload.bytes[1] = 0x02;
                
                if len(payload) >= 3:
                     pin = payload[0]
                     cmd = payload[1]
                     val = payload[2]
                     
                     if cmd == 0x02: # ACK/SET_REPLY
                         state = "ON" if val == 1 else "OFF"
                         print(f"\n✅ NODE CONFIRMED: Pin {pin} is now {state}! (Loop verified)")
                     elif cmd == 0xF2: # Request
                         pass
    except Exception as e:
        print(f"Error parsing: {e}")

def main():
    print(f"Connecting to Gateway on {GATEWAY_PORT}...")
    try:
        interface = meshtastic.serial_interface.SerialInterface(GATEWAY_PORT)
        pub.subscribe(onReceive, "meshtastic.receive")
        print("Connected!")
    except Exception as e:
        print(f"Failed to connect: {e}")
        return

    target_id = input("Enter Heltec Node ID (e.g., !1234abcd) or press Enter for Broadcast: ").strip()
    if not target_id:
        target_id = "^all" # Broadcast
    
    # Clean ID
    if target_id != "^all" and not target_id.startswith('!'):
        target_id = '!' + target_id

    # channel = 35 # White LED on Heltec V3
    
    print("\nUser Commands:")
    print("1: Turn ON LED")
    print("0: Turn OFF LED")
    print("p: Change Pin (Current: 35)")
    print("q: Quit")

    current_pin = 35

    while True:
        cmd_input = input(f"\nCommand for {target_id} [Pin {current_pin}] > ").strip().lower()
        
        if cmd_input == 'q':
            break
        
        if cmd_input == 'p':
            try:
                new_pin = int(input("Enter new Pin Number: "))
                current_pin = new_pin
                print(f"Pin changed to {current_pin}")
            except:
                print("Invalid number")
            continue
        
        val = 0
        if cmd_input == '1':
            val = 1
        elif cmd_input == '0':
            val = 0
        else:
            continue

        print(f"Sending SET Pin {current_pin} -> {val} to {target_id}...")
        
        # Payload: [Channel] [Cmd=0xF2] [Val]
        payload = bytes([current_pin, 0xF2, val])
        
        try:
            interface.sendData(
                payload, 
                target_id, 
                portNum=64, # PORT_AUTOMATION_APP
                wantAck=True
            )
            print("Sent!")
        except Exception as e:
            print(f"Send Failed: {e}")

    interface.close()

if __name__ == "__main__":
    main()
