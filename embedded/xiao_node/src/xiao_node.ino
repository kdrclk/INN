#include "mesh_protocol.h"
#include <AES.h>
#include <Arduino.h>
#include <CTR.h>
#include <Preferences.h>
#include <RadioLib.h>

// --- PIN DEFINITIONS (Check your wiring!) ---
// --- PIN DEFINITIONS (Seeed Wio-SX1262 Kit B2B Connector) ---
// These are INTERNAL GPIOs connected via the board-to-board connector.
// They are NOT the D0-D10 header pins!
#define LORA_CS 21   // GPIO 21
#define LORA_BUSY 13 // GPIO 13
#define LORA_RST 14  // GPIO 14
#define LORA_DIO1 46 // GPIO 46 (IRQ)

// SPI Pins for Wio Kit
#define LORA_SCK 9
#define LORA_MISO 10
#define LORA_MOSI 11

// If you are using SX1276 (Ra-02), Uncomment this:
// #define USE_SX1276

// --- LORA CONFIG ---
#define RF_FREQUENCY 868.0
#define LORA_BW 125.0
#define LORA_SF 9
#define LORA_CR 5
#define LORA_SYNC 0x12
#define LORA_PREAMBLE 8
#define TX_POWER 20

// --- AES SECURITY ---
// Must match Gateway Key
uint8_t AES_KEY[16] = {0x41, 0x42, 0x43, 0x44, 0x31, 0x32, 0x33, 0x34,
                       0x58, 0x59, 0x5A, 0x57, 0x00, 0x01, 0x02, 0x03};

// --- GLOBALS ---
// Initialize SPI with custom pins for Wio Kit
SPIClass runSPI(HSPI); // Use HSPI or VSPI
SX1262 radio = new Module(LORA_CS, LORA_DIO1, LORA_RST, LORA_BUSY, runSPI);
// If using SX1276, use: SX1276 radio = new Module(LORA_CS, LORA_DIO1,
// LORA_RST); (And remove busy)

uint32_t NODE_ID = 0;
Preferences prefs;
AES128 aes;
CTR<AES128> ctext;

volatile bool receivedFlag = false;
volatile bool enableInterrupt = true;

// --- SENSOR SIMULATION ---
// We will use Channel 04 for Relay, 05 for Sensor
struct SensorState {
  uint8_t channel;
  uint8_t type; // 1=Sensor, 2=Actuator
  uint8_t pin;
  int state;
};

// Simple Configuration for Demo
SensorState relay = {
    35, 2, D5,
    0}; // Actuator on D5 (User asked for Ch35, but we map to physical)

// --- INTERRUPT HANDLER ---
#if defined(ESP8266) || defined(ESP32)
ICACHE_RAM_ATTR
#endif
void setFlag(void) {
  if (!enableInterrupt) {
    return;
  }
  receivedFlag = true;
}

// --- UTILS ---
String bufferToHex(uint8_t *payload, uint8_t len) {
  String s = "";
  for (int i = 0; i < len; i++) {
    if (payload[i] < 16)
      s += "0";
    s += String(payload[i], HEX);
  }
  s.toUpperCase();
  return s;
}

void encryptPayload(uint8_t *in, uint8_t *out, uint8_t len, uint32_t iv) {
  ctext.setKey(AES_KEY, 16);
  // IV construction used in Heltec mbedtls ECB might differ slightly
  // But for simple ECB we don't need IV.
  // Wait, Heltec code used ECB (Electronic Code Book) which has NO IV.
  // Here we use CTR? No, we must match ECB.
  // RadioLib Crypto doesn't have ECB easily?
  // Let's implement simple XOR wrapper or use the Crypto lib properly.
  // Actually, Heltec code used mbedtls_aes_crypt_ecb.
  // We should process 16-byte blocks.

  // Re-init AES for ECB-like usage (raw block encryption)
  aes.setKey(AES_KEY, 16);
  for (int i = 0; i < len; i += 16) {
    aes.encryptBlock(out + i, in + i); // Encrypts IN to OUT
  }
}

void decryptPayload(uint8_t *in, uint8_t *out, uint8_t len) {
  aes.setKey(AES_KEY, 16);
  for (int i = 0; i < len; i += 16) {
    aes.decryptBlock(out + i, in + i);
  }
}

void sendPacket(uint8_t *payload, uint8_t len, uint8_t type) {
  MeshPacket pkt;
  pkt.header.senderId = NODE_ID;
  pkt.header.targetId = GATEWAY_ADDR;
  pkt.header.type = type;
  pkt.header.packetId = random(0xFFFF);
  pkt.header.hopCount = MAX_HOPS;
  pkt.header.payloadLen = len;
  pkt.header.crc = 0;

  // Encrypt
  uint8_t padLen = (len % 16 == 0) ? len : ((len / 16) + 1) * 16;
  encryptPayload(payload, pkt.payload, padLen, 0);

  // Send
  int state = radio.transmit((uint8_t *)&pkt, sizeof(MeshHeader) + padLen);
  if (state == RADIOLIB_ERR_NONE) {
    Serial.printf("[TX] Sent %d bytes. ID:%d\n", len, pkt.header.packetId);
  } else {
    Serial.printf("[TX] Failed, code %d\n", state);
  }

  // Re-enable RX
  radio.startReceive();
}

void processCommand(uint8_t *data, uint8_t len) {
  // Format: [Channel] [CmdType] [Val]
  if (len < 3)
    return;
  uint8_t ch = data[0];
  uint8_t cmd = data[1];
  uint8_t val = data[2];

  Serial.printf("[CMD] Ch:%d Cmd:%02X Val:%d\n", ch, cmd, val);

  // Hande Actuator Set (0x02 or 0xF2 - Gateway translates)
  // Bridge sends 0xF2, Gateway might forward it raw or as 0x02?
  // Heltec Node logic expects what?
  // Let's handle both.

  if (ch == relay.channel) {
    if (cmd == 0x02 || cmd == 0xF2) {
      Serial.printf("Set Relay -> %d\n", val);
      digitalWrite(relay.pin, val);
      relay.state = val;

      // Send ACK: [RelayCh] [0x02] [Val]
      uint8_t ack[16] = {0};
      ack[0] = relay.channel;
      ack[1] = 0x02;
      ack[2] = val;
      sendPacket(ack, 16, TYPE_DATA); // Reply as DATA to Gateway
    }
  }

  if (cmd == 0xFF) { // Reboot
    ESP.restart();
  }
}

void setup() {
  Serial.begin(115200);
  delay(3000); // Wait for Serial Monitor
  Serial.println("--- XIAO Node Startup ---");
  Serial.println("Attempting to detect LoRa Hardware...");

  // Init ID
  prefs.begin("node_config", false);
  NODE_ID = prefs.getUInt("node_id", 0);
  if (NODE_ID == 0) {
    uint64_t chipid = ESP.getEfuseMac();
    NODE_ID = (uint32_t)(chipid >> 32);
    prefs.putUInt("node_id", NODE_ID);
  }
  Serial.printf("Node ID: %08X\n", NODE_ID);

  pinMode(relay.pin, OUTPUT);
  digitalWrite(relay.pin, LOW);

  // --- ATTEMPT 1: Wio Kit B2B Pins (Internal) ---
  Serial.print("[Trial 1] Trying Wio Kit Pins (CS:21, RST:14, BUSY:13, "
               "DIO1:46, SPI:9/10/11)... ");
  runSPI.begin(LORA_SCK, LORA_MISO, LORA_MOSI, LORA_CS);
  // Re-create module with Wio pins
  radio = new Module(LORA_CS, LORA_DIO1, LORA_RST, LORA_BUSY, runSPI);

  int state =
      radio.begin(RF_FREQUENCY, LORA_BW, LORA_SF, LORA_CR, LORA_SYNC, TX_POWER);

  if (state == RADIOLIB_ERR_NONE) {
    Serial.println("SUCCESS! Detected Wio Kit.");
  } else {
    Serial.printf("Failed (Code %d). \n", state);

    // --- ATTEMPT 2: Standard Header Pins (External Wiring) ---
    Serial.print("[Trial 2] Trying Header Pins (CS:D4, RST:D2, BUSY:D3, "
                 "DIO1:D1, SPI:Standard)... ");
    // Note: Standard SPI on XIAO S3 is SCK(D8), MISO(D9), MOSI(D10).
    // We can use the default 'SPI' object or re-route 'runSPI'.
    // Let's use runSPI but with standard pins.
    runSPI.begin(D8, D9, D10, D4);
    // Re-create module with Header pins
    radio =
        new Module(D4, D1, D2, D3, runSPI); // CS=D4, DIO1=D1, RST=D2, BUSY=D3

    state = radio.begin(RF_FREQUENCY, LORA_BW, LORA_SF, LORA_CR, LORA_SYNC,
                        TX_POWER);
    if (state == RADIOLIB_ERR_NONE) {
      Serial.println("SUCCESS! Detected Header Wiring.");
    } else {
      Serial.printf("Failed (Code %d).\n", state);
      Serial.println("CRITICAL: LoRa Radio Not Found in ANY configuration.");
      Serial.println(
          "Check wiring: 3.3V, GND, MOSI, MISO, SCK, CS, RST, BUSY, DIO1.");
      while (true) {
        delay(1000);
        Serial.print(".");
      }
    }
  }

  radio.setDio1Action(setFlag);
  radio.startReceive();
}

void loop() {
  if (receivedFlag) {
    enableInterrupt = false;
    receivedFlag = false;

    uint8_t data[256];
    int state = radio.readData(data, radio.getPacketLength());

    if (state == RADIOLIB_ERR_NONE) {
      MeshPacket *pkt = (MeshPacket *)data;
      // Filter
      if (pkt->header.targetId == NODE_ID ||
          pkt->header.targetId == BROADCAST_ADDR) {
        Serial.printf("[RX] From Gateway for Me. Type:%02X\n",
                      pkt->header.type);

        // Decrypt
        uint8_t dec[MAX_PAYLOAD_SIZE];
        decryptPayload(pkt->payload, dec, pkt->header.payloadLen);

        if (pkt->header.type == TYPE_CMD) {
          processCommand(dec, pkt->header.payloadLen);
        }
      }
    }
    enableInterrupt = true;
    radio.startReceive();
  }

  // Heartbeat (Every 10s)
  static uint32_t lastHB = 0;
  if (millis() - lastHB > 10000) {
    lastHB = millis();
    // Send Bat/Status
    // Format: [Ch] [Type] [Data...]
    uint8_t pl[16] = {0};

    // 1. Report Relay
    pl[0] = relay.channel;
    pl[1] = 0x02; // Actuator
    pl[2] = digitalRead(relay.pin);
    sendPacket(pl, 16, TYPE_DATA);

    delay(500);

    // 2. Report Dummy Temp
    pl[0] = 36;   // Temp Sensor Ch
    pl[1] = 0x01; // Sensor
    int temp = 2500 + random(100);
    memcpy(&pl[2], &temp, 2);
    sendPacket(pl, 16, TYPE_DATA);
  }
}
