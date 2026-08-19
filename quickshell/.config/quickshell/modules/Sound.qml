import QtQuick
import qs.services as Services
import qs.modules

Pill {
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

  onClicked: Services.Audio.setMuted(!aud.muted)
  onWheel: (wheel) => {
    const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
    Services.Audio.adjustVolume(delta)
  }
}
