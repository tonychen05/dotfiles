import Quickshell
import QtQuick
import qs.modules

Pill {
  SystemClock { id: clock; precision: SystemClock.Minutes }

  Text {
    text:  Qt.formatDateTime(clock.date, "hh:mm")
    color: Colors.fg
    font.pixelSize: 12
  }
}
