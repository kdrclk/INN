
import meshtastic
import meshtastic.serial_interface
import time
from pubsub import pub

# GATEWAY (KOMUT GÖNDEREN)
GATEWAY_PORT = "COM3" 

def onReceive(packet, interface):
    try:
        # Debug: Print everything to see if WE get anything
        # print(f"Raw Packet: {packet}") 
        
        if 'decoded' in packet:
            decoded = packet['decoded']
            port = decoded.get('portnum')
            payload = decoded.get('payload', b'')
            
            # Catch ALL automation related packets or ACKs
            # Check for Int 64 OR String 'SERIAL_APP' (Meshtastic lib quirk)
            if port == 64 or str(port) == 'SERIAL_APP':
                print(f"\n[ACK/DATA] AUTOMATION PACKET! Payload: {payload.hex()}")
            elif port == 3 or str(port) == 'TEXT_MESSAGE_APP': 
                text = decoded.get('text', '')
                print(f"\n[MSG] Message Received: {text}")
            else:
                # Show other traffic too (Routing, Admin etc)
                print(f"[TRAFFIC] Port: {port} | Src: {packet.get('from', '?')} | PayloadLen: {len(payload)}")
                if len(payload) < 10:
                     print(f"   -> Raw: {payload.hex()}")
                
    except Exception as e:
        print(f"Receive Error: {e}")

def main():
    print(f"Gateway'e bağlanılıyor ({GATEWAY_PORT})...")
    try:
        interface = meshtastic.serial_interface.SerialInterface(GATEWAY_PORT)
        pub.subscribe(onReceive, "meshtastic.receive")
        
        # Gateway Bilgileri
        my_id_int = interface.myInfo.my_node_num
        my_id_hex = f"!{my_id_int:08x}"
        print(f"\nGATEWAY (Bu Cihaz) ID: {my_id_hex} ({my_id_int})")

        # Bağlı Node'lar
        print("\nAğdaki Diğer Düğümler (Nodes):")
        found_nodes = False
        for node in interface.nodes.values():
            node_id = node['num']
            # Kendi kendimizi listelemeyelim
            if node_id == my_id_int:
                continue
            
            found_nodes = True
            user = node.get('user', {})
            node_hex = f"!{node_id:08x}"
            print(f" -> ID: {node_hex} ({node_id}) - Name: {user.get('longName', 'Unknown')}")
            
        if not found_nodes:
            print(" -> Henüz hiç düğüm görünmüyor. (Cihazların açık ve birbirine yakın olduğundan emin olun)")

    except Exception as e:
        print(f"Bağlantı hatası: {e}")
        return

    print("\nOtomasyon Komut Testi Başlıyor...")
    print("--------------------------------")
    
    known_node_id = "!433dd468"
    target_input = input(f"Hedef Node ID'yi girin (Varsayılan: {known_node_id}): ").strip()
    target = target_input if target_input else known_node_id
    
    print(f"\nSeçilen Hedef: {target}")
    if target == "^all":
        print("UYARI: Broadcast (^all) modunda ACK (Yanıt) gelmeyebilir.")

    print("Komutlar: [1: ON, 0: OFF, q: Çıkış]")
    
    while True:
        cmd = input(f"\nKomut ({target}) > ").strip().lower()
        
        if cmd == 'q': break
        if cmd not in ['0', '1']: continue
        
        val = int(cmd)
        # Port 64 (Automation) Beklentisi: [Pin(8), Command(8), Value(8)]
        # Command 0xF2 = SET
        # Pin 35 (Heltec V3 White LED)
        payload = bytes([35, 0xF2, val])
        
        # Hedef ID İşleme (Destination ID Handling)
        dest_id = target
        if isinstance(target, str) and target.startswith('!'):
            try:
                dest_id = int(target[1:], 16) # Hex to Int
            except ValueError:
                print(f"Hata: Geçersiz ID formatı '{target}'.")
                continue
        
        print(f"Gönderiliyor: Pin 35 -> {val} (Hedef: {target})...")
        print(f"NOT: '1' gönderdiyseniz LED YANMALI, '0' gönderdiyseniz SÖNMELİ.")
        
        interface.sendData(payload, dest_id, portNum=64, wantAck=True)
        print("Gönderildi. Yanıt (ACK) bekleniyor...")
        
    interface.close()

if __name__ == "__main__":
    main()
