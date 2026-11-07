import QtQuick
import Quickshell
import qs.services as Services
import qs.modules

Pill {
  id: root

  required property string ownerId
  readonly property var aud: Services.Audio

  Text {
    text: (aud.muted         ? "󰝟"
         : aud.volume > 0.66 ? "󰕾"
         : aud.volume > 0.33 ? "󰖀"
         :                     "󰕿") + "  " + Math.round(aud.volume * 100) + "%"
    color: aud.muted ? Colors.fgDim : Colors.fg
    font.pixelSize: 12
    font.family: "JetBrainsMono Nerd Font"
  }

  onClicked: mouse => {
    if (mouse.button === Qt.LeftButton)
      aud.togglePanel(ownerId)
    else if (mouse.button === Qt.MiddleButton)
      aud.setMuted(!aud.muted)
  }
  onWheel: (wheel) => {
    const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
    Services.Audio.adjustVolume(delta)
  }

  LazyLoader {
    active: root.aud.panelOwner === root.ownerId

    VolumePanel {
      anchorItem: root
      ownerId: root.ownerId
    }
  }
}
