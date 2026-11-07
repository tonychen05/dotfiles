import QtQuick
import QtQuick.Controls as Controls
import Quickshell
import qs.modules
import qs.services as Services

PopupWindow {
  id: popup

  required property Item anchorItem
  required property string ownerId
  readonly property var aud: Services.Audio

  visible: true
  grabFocus: true
  implicitWidth: 360
  implicitHeight: 420
  color: "transparent"

  anchor {
    item: popup.anchorItem
    edges: Edges.Bottom | Edges.Right
    gravity: Edges.Bottom | Edges.Left
    margins.top: 6
  }

  onVisibleChanged: {
    if (!visible)
      aud.closePanel(ownerId)
  }

  Rectangle {
    anchors.fill: parent
    color: Colors.bg
    border.width: 1
    border.color: Colors.border

    FocusScope {
      anchors.fill: parent
      anchors.margins: 12
      focus: true

      Keys.onEscapePressed: popup.aud.closePanel(popup.ownerId)
      Component.onCompleted: forceActiveFocus()

      Column {
        anchors.fill: parent
        spacing: 10

        Row {
          width: parent.width
          height: 38
          spacing: 8

          Column {
            width: parent.width - muteButton.width - parent.spacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
              text: "Volume"
              color: Colors.fg
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 13
              font.bold: true
            }

            Text {
              width: parent.width
              text: popup.aud.sink?.description ?? "No audio output"
              color: Colors.accent2
              elide: Text.ElideRight
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 10
              font.bold: true
            }
          }

          Rectangle {
            id: muteButton
            width: 38
            height: 30
            anchors.verticalCenter: parent.verticalCenter
            color: muteMouse.containsMouse ? Colors.hover : "transparent"
            border.width: 1
            border.color: popup.aud.muted ? Colors.warn : Colors.border
            opacity: popup.aud.sink ? 1 : 0.4

            Text {
              anchors.centerIn: parent
              text: popup.aud.muted ? "󰝟" : "󰕾"
              color: popup.aud.muted ? Colors.warn : Colors.fg
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 15
            }

            MouseArea {
              id: muteMouse
              anchors.fill: parent
              enabled: popup.aud.sink !== null
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: popup.aud.setMuted(!popup.aud.muted)
            }
          }
        }

        Controls.Slider {
          id: masterSlider
          width: parent.width
          height: 24
          from: 0
          to: 1
          value: popup.aud.volume
          enabled: popup.aud.sink !== null
          onMoved: popup.aud.setVolume(value)

          background: Rectangle {
            x: masterSlider.leftPadding
            y: masterSlider.topPadding + masterSlider.availableHeight / 2 - height / 2
            width: masterSlider.availableWidth
            height: 4
            color: Colors.surface

            Rectangle {
              width: masterSlider.visualPosition * parent.width
              height: parent.height
              color: Colors.accent
            }
          }

          handle: Rectangle {
            x: masterSlider.leftPadding + masterSlider.visualPosition * (masterSlider.availableWidth - width)
            y: masterSlider.topPadding + masterSlider.availableHeight / 2 - height / 2
            width: 12
            height: 12
            color: Colors.fg
            border.width: 1
            border.color: Colors.border
          }
        }

        Rectangle {
          width: parent.width
          height: 1
          color: Colors.border
        }

        Text {
          text: "OTHER OUTPUTS"
          color: Colors.accent2
          font.family: "JetBrainsMono Nerd Font"
          font.pixelSize: 9
          font.bold: true
        }

        Text {
          visible: popup.aud.outputs.length <= 1
          width: parent.width
          text: popup.aud.outputs.length === 0 ? "No audio outputs found" : "No other outputs"
          color: Colors.fgDim
          horizontalAlignment: Text.AlignHCenter
          font.family: "JetBrainsMono Nerd Font"
          font.pixelSize: 10
        }

        Flickable {
          width: parent.width
          height: parent.height - y
          clip: true
          contentHeight: outputColumn.implicitHeight
          boundsBehavior: Flickable.StopAtBounds

          Column {
            id: outputColumn
            width: parent.width
            spacing: 4

            Repeater {
              model: popup.aud.outputs

              delegate: Rectangle {
                id: outputRow
                required property var modelData
                readonly property var node: modelData
                readonly property bool current: node === popup.aud.sink

                visible: !current
                width: outputColumn.width
                height: visible ? 72 : 0
                color: "transparent"
                border.width: visible ? 1 : 0
                border.color: Colors.border

                Text {
                  anchors.left: parent.left
                  anchors.leftMargin: 9
                  anchors.right: selectButton.left
                  anchors.rightMargin: 8
                  anchors.top: parent.top
                  anchors.topMargin: 8
                  text: outputRow.node.description || outputRow.node.nickname || outputRow.node.name
                  color: Colors.fg
                  elide: Text.ElideRight
                  font.family: "JetBrainsMono Nerd Font"
                  font.pixelSize: 10
                }

                Rectangle {
                  id: selectButton
                  anchors.right: deviceMute.left
                  anchors.rightMargin: 5
                  anchors.top: parent.top
                  anchors.topMargin: 6
                  width: 42
                  height: 24
                  color: selectMouse.containsMouse ? Colors.hover : "transparent"
                  border.width: 1
                  border.color: Colors.border

                  Text {
                    anchors.centerIn: parent
                    text: "Use"
                    color: Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 8
                  }

                  MouseArea {
                    id: selectMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: popup.aud.setOutput(outputRow.node)
                  }
                }

                Rectangle {
                  id: deviceMute
                  anchors.right: parent.right
                  anchors.rightMargin: 7
                  anchors.top: parent.top
                  anchors.topMargin: 6
                  width: 26
                  height: 24
                  color: deviceMuteMouse.containsMouse ? Colors.hover : "transparent"
                  border.width: 1
                  border.color: outputRow.node.audio?.muted ? Colors.warn : Colors.border

                  Text {
                    anchors.centerIn: parent
                    text: outputRow.node.audio?.muted ? "󰝟" : "󰕾"
                    color: outputRow.node.audio?.muted ? Colors.warn : Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                  }

                  MouseArea {
                    id: deviceMuteMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: popup.aud.setMutedFor(outputRow.node, !outputRow.node.audio.muted)
                  }
                }

                Controls.Slider {
                  id: deviceSlider
                  anchors.left: parent.left
                  anchors.leftMargin: 9
                  anchors.right: percentText.left
                  anchors.rightMargin: 8
                  anchors.bottom: parent.bottom
                  anchors.bottomMargin: 7
                  height: 24
                  from: 0
                  to: 1
                  value: outputRow.node.audio?.volume ?? 0
                  onMoved: popup.aud.setVolumeFor(outputRow.node, value)

                  background: Rectangle {
                    x: deviceSlider.leftPadding
                    y: deviceSlider.topPadding + deviceSlider.availableHeight / 2 - height / 2
                    width: deviceSlider.availableWidth
                    height: 4
                    color: Colors.surface

                    Rectangle {
                      width: deviceSlider.visualPosition * parent.width
                      height: parent.height
                      color: Colors.accent2
                    }
                  }

                  handle: Rectangle {
                    x: deviceSlider.leftPadding + deviceSlider.visualPosition * (deviceSlider.availableWidth - width)
                    y: deviceSlider.topPadding + deviceSlider.availableHeight / 2 - height / 2
                    width: 10
                    height: 10
                    color: Colors.fg
                    border.width: 1
                    border.color: Colors.border
                  }
                }

                Text {
                  id: percentText
                  anchors.right: parent.right
                  anchors.rightMargin: 9
                  anchors.verticalCenter: deviceSlider.verticalCenter
                  width: 32
                  text: Math.round((outputRow.node.audio?.volume ?? 0) * 100) + "%"
                  color: Colors.fgDim
                  horizontalAlignment: Text.AlignRight
                  font.family: "JetBrainsMono Nerd Font"
                  font.pixelSize: 8
                }
              }
            }
          }
        }
      }
    }
  }
}
