#include "AutomationModule.h"
#include "MeshService.h"
#include "mesh/generated/meshtastic/telemetry.pb.h"

AutomationModule::AutomationModule()
    : SinglePortModule("Automation", PORT_AUTOMATION_APP) {}

void AutomationModule::setup() {
  // Initialize Hardware
  pinMode(RELAY_PIN, OUTPUT);
  digitalWrite(RELAY_PIN, LOW);

  LOG_INFO("AutomationModule Initialized! Relay on GPIO %d", RELAY_PIN);
}

void AutomationModule::loop() {
  // Example: Report Sensor Data every 30 seconds
  if (millis() - lastReportTime > 30000) {
    lastReportTime = millis();
    sendSensorReport();
  }
}

void AutomationModule::handleReceived(const meshtastic_MeshPacket &mp) {
  // We only receive packets destined for PORT_AUTOMATION_APP (64)
  // because we registered as a SinglePortModule.

  // Extract payload
  const uint8_t *data = mp.decoded.payload.bytes;
  size_t len = mp.decoded.payload.size;

  if (len > 0) {
    LOG_INFO("Automation Cmd Received from 0x%x, Len: %d", mp.from, len);
    processCommand(data, len, mp.from);
  }
}

void AutomationModule::processCommand(const uint8_t *data, size_t len,
                                      NodeId sender) {
  // Reuse our simple protocol: [Channel] [Cmd] [Val]
  if (len < 3)
    return;

  uint8_t channel = data[0];
  uint8_t cmd = data[1];
  uint8_t val = data[2];

  if (cmd == 0xF2 || cmd == 0x02) { // SET ACTUATOR
    LOG_INFO("SET RELAY Ch%d -> %d", channel, val);
    digitalWrite(RELAY_PIN, val);

    // Send ACK back
    // We use service->sendToMesh to reply
    meshtastic_DataPacket p = meshtastic_DataPacket_init_default;
    p.portnum = PORT_AUTOMATION_APP;

    uint8_t ackPayload[3] = {channel, 0x02, val}; // ACK Format

    // Helper to send (Meshtastic 2.x API might differ slightly, checking
    // generic)
    service->sendToMesh(ackPayload, 3, meshtastic_MeshPacket_Priority_RELIABLE,
                        true);
  }
}

void AutomationModule::sendSensorReport() {
  // Create payload: [Channel] [Type] [Val_High] [Val_Low]
  uint8_t payload[4];
  payload[0] = 5;    // Channel 5
  payload[1] = 0x01; // Sensor Type

  int val = analogRead(A0); // Read some sensor
  payload[2] = (val >> 8) & 0xFF;
  payload[3] = val & 0xFF;

  LOG_INFO("Sending Sensor Report: %d", val);

  // Broadcast to Mesh (Dest 0 = Broadcast, or specific node)
  service->sendToMesh(payload, 4, meshtastic_MeshPacket_Priority_BACKGROUND,
                      false);
}
