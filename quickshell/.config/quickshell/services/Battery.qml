pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  property int  pct:      0
  property bool charging: false

  Process {
    id: battProc
    command: ["sh", "-c", "d=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1); cat \"$d/capacity\" \"$d/status\" 2>/dev/null"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n")
        pct      = parseInt(lines[0]) || 0
        charging = (lines[1] || "").trim() === "Charging"
      }
    }
  }

  Timer {
    interval: 30000
    repeat:   true
    running:  true
    onTriggered: {
      battProc.running = false
      battProc.running = true
    }
  }
}
