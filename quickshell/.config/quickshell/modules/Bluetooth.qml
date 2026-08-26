import QtQuick
import Quickshell
import qs.services as Services
import qs.modules

Pill {
  id: root

  required property string ownerId
  readonly property var bt: Services.Bluetooth

  onClicked: mouse => {
    if (mouse.button === Qt.LeftButton)
      bt.togglePanel(ownerId)
  }

  Text {
    text:  bt.connected ? "󰂱" : bt.powered ? "󰂯" : "󰂲"
    color: bt.connected ? Colors.accent : bt.powered ? Colors.fg : Colors.fgDim
    font.pixelSize: 14
    font.family: "JetBrainsMono Nerd Font"
  }

  LazyLoader {
    active: root.bt.panelOwner === root.ownerId

    BluetoothPanel {
      anchorItem: root
      ownerId: root.ownerId
    }
  }
}
