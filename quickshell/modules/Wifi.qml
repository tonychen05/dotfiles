import QtQuick
import QtQuick.Controls
import qs.services as Services
import qs.modules

Pill {
  readonly property var net: Services.Network

  Text {
    text: net.strength <= 0 ? "󰤭"
        : net.strength < 40 ? "󰤟"
        : net.strength < 70 ? "󰤢"
        :                     "󰤨"
    color: net.strength > 0 ? Colors.fg : Colors.fgDim
    font.pixelSize: 14
    font.family: "JetBrainsMono Nerd Font"
  }

  ToolTip.visible: hovered
  ToolTip.text:    net.connected ? net.ssid : "Not connected"
}
