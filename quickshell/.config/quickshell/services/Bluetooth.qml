pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  property bool powered:   false
  property bool connected: false

  Process {
    id: btProc
    command: ["bluetoothctl", "show"]
    running: true

    stdout: SplitParser {
      onRead: data => {
        powered   = data.includes("Powered: yes")
        connected = data.includes("Connected: yes")
      }
    }
  }

  Timer {
    interval: 10000
    repeat:   true
    running:  true
    onTriggered: {
      btProc.running = false
      btProc.running = true
    }
  }
}
