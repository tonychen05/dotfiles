pragma Singleton
import Quickshell
import Quickshell.Services.UPower
import QtQuick

Singleton {
  readonly property var device: UPower.displayDevice
  readonly property int pct: device?.ready ? Math.round(device.percentage * 100) : 0
  readonly property bool charging: device?.state === UPowerDeviceState.Charging
}
