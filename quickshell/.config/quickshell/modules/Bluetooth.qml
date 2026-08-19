import QtQuick
import qs.services as Services
import qs.modules

Pill {
  readonly property var bt: Services.Bluetooth

  Text {
    text:  bt.connected ? "󰂱" : bt.powered ? "󰂯" : "󰂲"
    color: bt.connected ? Colors.accent : bt.powered ? Colors.fg : Colors.fgDim
    font.pixelSize: 14
    font.family: "JetBrainsMono Nerd Font"
  }
}
