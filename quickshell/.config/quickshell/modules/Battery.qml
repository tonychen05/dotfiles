import QtQuick
import qs.services as Services
import qs.modules

Pill {
  readonly property var bat: Services.Battery

  Text {
    text: {
      const icon = bat.charging ? "󰂄"
                 : bat.pct > 80  ? "󰁹"
                 : bat.pct > 60  ? "󰁾"
                 : bat.pct > 40  ? "󰁼"
                 : bat.pct > 20  ? "󰁺"
                 :                 "󰂃"
      return icon + " " + bat.pct + "%"
    }
    color: bat.pct < 20 && !bat.charging ? Colors.warn : Colors.fg
    font.pixelSize: 12
    font.family: "JetBrainsMono Nerd Font"
  }
}
