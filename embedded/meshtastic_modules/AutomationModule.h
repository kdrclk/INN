#pragma once
#include "modules/SinglePortModule.h"

// Define our Private Port for Automation Traffic
// Meshtastic allows private apps on ports > 64
#define PORT_AUTOMATION_APP 64

class AutomationModule : public SinglePortModule {
public:
  AutomationModule();

  // Called when the mesh starts up
  virtual void setup();

  // Called periodically (we use this for sensor reading)
  virtual void loop();

  // Called when a packet arrives on our PORT_AUTOMATION_APP
  virtual void handleReceived(const meshtastic_MeshPacket &mp);

private:
  uint32_t lastReportTime = 0;

  // Define your Hardware Pins here (Or match your XIAO/Heltec setup)
  // For XIAO + Wio Kit:
  const int RELAY_PIN = D5; // Example Pin

  void processCommand(const uint8_t *data, size_t len, NodeId sender);
  void sendSensorReport();
};
