pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  property string ssid:     ""
  property int    strength: 0
  readonly property bool connected: ssid !== ""

  Process {
    id: wifiProc
    command: ["nmcli", "-t", "-f", "ACTIVE,SSID,SIGNAL", "device", "wifi"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        const active = text.trim().split("\n").find(l => l.startsWith("yes:"))
        if (active) {
          const p = active.split(":")
          strength = parseInt(p[p.length - 1]) || 0
          ssid     = p.slice(1, p.length - 1).join(":")
        } else {
          strength = 0
          ssid     = ""
        }
      }
    }
  }

  Timer {
    interval: 15000
    repeat:   true
    running:  true
    onTriggered: {
      wifiProc.running = false
      wifiProc.running = true
    }
  }
}
