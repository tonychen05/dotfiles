pragma Singleton
import Quickshell
import Quickshell.Networking
import QtQuick

Singleton {
  readonly property var wifiDevice: Networking.devices.values.find(device =>
    device.type === DeviceType.Wifi && device.connected
  ) ?? null
  readonly property var network: wifiDevice?.networks.values.find(network => network.connected) ?? null

  readonly property string ssid: network?.name ?? ""
  readonly property int strength: Math.round((network?.signalStrength ?? 0) * 100)
  readonly property bool connected: network?.connected ?? false
}
