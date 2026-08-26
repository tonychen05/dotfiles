import QtQuick
import Quickshell
import qs.modules
import qs.services as Services

PopupWindow {
  id: popup

  required property Item anchorItem
  required property string ownerId
  readonly property var bt: Services.Bluetooth

  visible: true
  grabFocus: true
  implicitWidth: 360
  implicitHeight: 520
  color: "transparent"

  anchor {
    item: popup.anchorItem
    edges: Edges.Bottom | Edges.Right
    gravity: Edges.Bottom | Edges.Left
    margins.bottom: 6
  }

  onVisibleChanged: {
    if (!visible && bt.panelOwner === ownerId)
      bt.closePanel(ownerId)
  }

  Rectangle {
    anchors.fill: parent
    color: Colors.bg
    border.width: 1
    border.color: Colors.border

    FocusScope {
      id: panel
      anchors.fill: parent
      focus: true

      property string confirmAddress: ""
      readonly property var deviceRows: popup.bt.connectedRows
        .concat(popup.bt.pairedRows)
        .concat(popup.bt.availableRows)
      readonly property var displayRows: buildDisplayRows()

      function buildDisplayRows() {
        const result = []
        const sections = [
          ["Connected", popup.bt.connectedRows],
          ["Paired", popup.bt.pairedRows],
          ["Available", popup.bt.availableRows]
        ]
        for (const section of sections) {
          if (section[1].length === 0)
            continue
          result.push({ isHeader: true, title: section[0] })
          for (const row of section[1])
            result.push(Object.assign({ isHeader: false }, row))
        }
        return result
      }

      function selectedRow() {
        if (deviceRows.length === 0)
          return null
        const index = Math.max(0, Math.min(deviceList.currentIndex, deviceRows.length - 1))
        return deviceRows[index]
      }

      function moveSelection(delta) {
        if (deviceRows.length === 0)
          return
        deviceList.currentIndex = Math.max(0, Math.min(deviceRows.length - 1, deviceList.currentIndex + delta))
        deviceList.positionViewAtIndex(displayIndexFor(deviceRows[deviceList.currentIndex].address), ListView.Contain)
      }

      function displayIndexFor(address) {
        return displayRows.findIndex(row => !row.isHeader && row.address === address)
      }

      function requestForget(address) {
        const row = popup.bt.rowFor(address)
        if (row?.paired)
          confirmAddress = address
      }

      function acceptForget() {
        if (!confirmAddress)
          return
        popup.bt.forgetDevice(confirmAddress)
        confirmAddress = ""
      }

      Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
          if (popup.bt.authPrompt)
            popup.bt.cancelPairing("")
          else if (confirmAddress)
            confirmAddress = ""
          else
            popup.bt.closePanel(popup.ownerId)
          event.accepted = true
        } else if (popup.bt.authPrompt || confirmAddress) {
          if (confirmAddress && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Y)) {
            acceptForget()
            event.accepted = true
          }
        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_J) {
          moveSelection(1)
          event.accepted = true
        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) {
          moveSelection(-1)
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
          const row = selectedRow()
          if (row)
            popup.bt.activateDevice(row.address)
          event.accepted = true
        } else if (event.key === Qt.Key_Delete || event.key === Qt.Key_X) {
          const row = selectedRow()
          if (row)
            requestForget(row.address)
          event.accepted = true
        } else if (event.key === Qt.Key_B) {
          popup.bt.setPowered(!popup.bt.powered)
          event.accepted = true
        }
      }

      Component.onCompleted: forceActiveFocus()

      Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Item {
          width: parent.width
          height: 34

          Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
              text: "Bluetooth"
              color: Colors.fg
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 13
              font.bold: true
            }

            Text {
              text: !popup.bt.available ? "Adapter unavailable"
                : popup.bt.powered ? (popup.bt.discovering ? "Scanning for devices" : "On") : "Off"
              color: Colors.fgDim
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 9
            }
          }

          Rectangle {
            id: powerSwitch
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 38
            height: 20
            color: popup.bt.powered ? Colors.accent : Colors.fgDim
            opacity: popup.bt.available ? 1 : 0.45
            border.width: 1
            border.color: Colors.border

            Rectangle {
              width: 14
              height: 14
              x: popup.bt.powered ? parent.width - width - 3 : 3
              anchors.verticalCenter: parent.verticalCenter
              color: Colors.bg

              Behavior on x { NumberAnimation { duration: 100 } }
            }

            MouseArea {
              anchors.fill: parent
              enabled: popup.bt.available
              cursorShape: Qt.PointingHandCursor
              onClicked: popup.bt.setPowered(!popup.bt.powered)
            }
          }
        }

        Rectangle {
          width: parent.width
          height: 1
          color: Colors.border
        }

        Item {
          width: parent.width
          height: parent.height - 34 - 1 - parent.spacing * 2

          Text {
            anchors.centerIn: parent
            width: parent.width - 24
            visible: !popup.bt.available || !popup.bt.powered || (panel.deviceRows.length === 0 && !popup.bt.discovering)
            text: !popup.bt.available ? "No Bluetooth adapter found"
              : !popup.bt.powered ? "Bluetooth is off\nPress b to turn it on"
              : "No devices found"
            color: Colors.fgDim
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            lineHeight: 1.5
          }

          ListView {
            id: deviceList
            anchors.fill: parent
            visible: popup.bt.available && popup.bt.powered && panel.displayRows.length > 0
            clip: true
            spacing: 2
            model: panel.displayRows
            currentIndex: 0
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
              id: delegateRoot
              required property var modelData
              readonly property int deviceIndex: modelData.isHeader
                ? -1
                : panel.deviceRows.findIndex(row => row.address === modelData.address)
              width: ListView.view.width
              height: modelData.isHeader ? 28 : 48

              Text {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 5
                visible: delegateRoot.modelData.isHeader
                text: delegateRoot.modelData.title ?? ""
                color: Colors.accent2
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
                font.bold: true
                font.capitalization: Font.AllUppercase
              }

              Rectangle {
                anchors.fill: parent
                visible: !delegateRoot.modelData.isHeader
                color: delegateRoot.deviceIndex === deviceList.currentIndex ? Colors.hover : "transparent"
                border.width: delegateRoot.deviceIndex === deviceList.currentIndex ? 1 : 0
                border.color: Colors.border

                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  onEntered: deviceList.currentIndex = delegateRoot.deviceIndex
                  onDoubleClicked: popup.bt.activateDevice(delegateRoot.modelData.address)
                }

                Image {
                  id: deviceIcon
                  anchors.left: parent.left
                  anchors.leftMargin: 8
                  anchors.verticalCenter: parent.verticalCenter
                  width: 20
                  height: 20
                  source: Quickshell.iconPath(delegateRoot.modelData.icon ?? "bluetooth")
                  sourceSize.width: 20
                  sourceSize.height: 20
                }

                Text {
                  anchors.centerIn: deviceIcon
                  visible: deviceIcon.status === Image.Error
                  text: "󰂯"
                  color: Colors.fg
                  font.family: "JetBrainsMono Nerd Font"
                  font.pixelSize: 14
                }

                Column {
                  anchors.left: deviceIcon.right
                  anchors.leftMargin: 8
                  anchors.right: actionButton.left
                  anchors.rightMargin: 8
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: 2

                  Text {
                    width: parent.width
                    text: delegateRoot.modelData.name ?? "Unknown device"
                    color: Colors.fg
                    elide: Text.ElideRight
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                  }

                  Text {
                    width: parent.width
                    text: {
                      const pending = popup.bt.pendingKind(delegateRoot.modelData.address)
                      if (pending)
                        return pending.charAt(0).toUpperCase() + pending.slice(1) + "…"
                      const state = delegateRoot.modelData.connected ? "Connected"
                        : delegateRoot.modelData.paired ? "Paired" : "Available"
                      return delegateRoot.modelData.batteryAvailable
                        ? state + " · " + delegateRoot.modelData.batteryPercent + "%"
                        : state
                    }
                    color: delegateRoot.modelData.connected ? Colors.ok : Colors.fgDim
                    elide: Text.ElideRight
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 8
                  }
                }

                Rectangle {
                  id: actionButton
                  anchors.right: forgetButton.visible ? forgetButton.left : parent.right
                  anchors.rightMargin: 6
                  anchors.verticalCenter: parent.verticalCenter
                  width: 70
                  height: 25
                  color: actionMouse.containsMouse ? Colors.hover : "transparent"
                  border.width: 1
                  border.color: Colors.border
                  opacity: popup.bt.isPending(delegateRoot.modelData.address) ? 0.45 : 1

                  Text {
                    anchors.centerIn: parent
                    text: delegateRoot.modelData.connected ? "Disconnect"
                      : delegateRoot.modelData.paired ? "Connect" : "Pair"
                    color: Colors.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 8
                  }

                  MouseArea {
                    id: actionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: !popup.bt.isPending(delegateRoot.modelData.address)
                    onClicked: popup.bt.activateDevice(delegateRoot.modelData.address)
                  }
                }

                Rectangle {
                  id: forgetButton
                  visible: !delegateRoot.modelData.isHeader && (delegateRoot.modelData.paired ?? false)
                  anchors.right: parent.right
                  anchors.rightMargin: 6
                  anchors.verticalCenter: parent.verticalCenter
                  width: 25
                  height: 25
                  color: forgetMouse.containsMouse ? Colors.hover : "transparent"
                  border.width: 1
                  border.color: Colors.border

                  Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: Colors.warn
                    font.pixelSize: 15
                  }

                  MouseArea {
                    id: forgetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.requestForget(delegateRoot.modelData.address)
                  }
                }
              }
            }

            footer: Item {
              width: ListView.view.width
              height: popup.bt.discovering ? 32 : 8

              Text {
                anchors.centerIn: parent
                visible: popup.bt.discovering
                text: "Scanning…"
                color: Colors.fgDim
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
              }
            }
          }

          Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: errorText.implicitHeight + 12
            visible: popup.bt.errorMessage !== ""
            color: Colors.bg
            border.width: 1
            border.color: Colors.warn

            Text {
              id: errorText
              anchors.centerIn: parent
              width: parent.width - 16
              text: popup.bt.errorMessage
              color: Colors.fg
              wrapMode: Text.Wrap
              horizontalAlignment: Text.AlignHCenter
              font.family: "JetBrainsMono Nerd Font"
              font.pixelSize: 9
            }
          }

          Rectangle {
            anchors.fill: parent
            visible: panel.confirmAddress !== ""
            color: Colors.bg
            border.width: 1
            border.color: Colors.warn

            Column {
              anchors.centerIn: parent
              width: parent.width - 40
              spacing: 14

              Text {
                width: parent.width
                text: "Forget " + (popup.bt.rowFor(panel.confirmAddress)?.name ?? "this device") + "?"
                color: Colors.fg
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
              }

              Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                PanelButton {
                  label: "Cancel"
                  onClicked: panel.confirmAddress = ""
                }
                PanelButton {
                  label: "Forget"
                  warning: true
                  onClicked: panel.acceptForget()
                }
              }
            }
          }

          Rectangle {
            id: authOverlay
            anchors.fill: parent
            visible: popup.bt.authPrompt !== null
            color: Colors.bg
            border.width: 1
            border.color: Colors.accent

            readonly property var prompt: popup.bt.authPrompt ?? ({})
            readonly property bool needsInput: prompt.kind === "pin" || prompt.kind === "passkey"
            readonly property bool needsConfirmation: prompt.kind === "confirmation" || prompt.kind === "authorization"

            Column {
              anchors.centerIn: parent
              width: parent.width - 40
              spacing: 12

              Text {
                width: parent.width
                text: {
                  if (authOverlay.prompt.kind === "pin") return "Enter the device PIN"
                  if (authOverlay.prompt.kind === "passkey") return "Enter the numeric passkey"
                  if (authOverlay.prompt.kind === "confirmation") return "Does this code match?"
                  if (authOverlay.prompt.kind === "authorization") return "Allow this pairing request?"
                  return "Use this code on the device"
                }
                color: Colors.fg
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
              }

              Text {
                width: parent.width
                visible: authOverlay.prompt.code !== undefined
                text: authOverlay.prompt.code ?? ""
                color: Colors.accent2
                horizontalAlignment: Text.AlignHCenter
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 22
                font.letterSpacing: 3
              }

              Rectangle {
                width: parent.width
                height: 34
                visible: authOverlay.needsInput
                color: Colors.surface
                border.width: 1
                border.color: input.activeFocus ? Colors.accent : Colors.border

                TextInput {
                  id: input
                  anchors.fill: parent
                  anchors.margins: 8
                  color: Colors.fg
                  selectionColor: Colors.accent
                  font.family: "JetBrainsMono Nerd Font"
                  font.pixelSize: 11
                  echoMode: TextInput.Password
                  inputMethodHints: authOverlay.prompt.kind === "passkey" ? Qt.ImhDigitsOnly : Qt.ImhNone
                  maximumLength: authOverlay.prompt.kind === "passkey" ? 6 : 16
                  onAccepted: {
                    if (text !== "")
                      popup.bt.respondToPrompt(authOverlay.prompt.kind, text)
                  }
                }
              }

              Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                PanelButton {
                  label: "Cancel"
                  onClicked: popup.bt.cancelPairing("")
                }
                PanelButton {
                  visible: authOverlay.needsInput
                  label: "Submit"
                  enabled: input.text !== ""
                  onClicked: popup.bt.respondToPrompt(authOverlay.prompt.kind, input.text)
                }
                PanelButton {
                  visible: authOverlay.needsConfirmation
                  label: "Confirm"
                  onClicked: popup.bt.respondToPrompt("accept", "")
                }
              }
            }

            onVisibleChanged: {
              if (visible && needsInput) {
                input.text = ""
                input.forceActiveFocus()
              } else if (!visible) {
                panel.forceActiveFocus()
              }
            }
          }
        }
      }
    }
  }

  component PanelButton: Rectangle {
    id: button
    property string label: ""
    property bool warning: false
    signal clicked()

    width: Math.max(72, buttonText.implicitWidth + 20)
    height: 28
    color: buttonMouse.containsMouse ? Colors.hover : "transparent"
    border.width: 1
    border.color: warning ? Colors.warn : Colors.border
    opacity: enabled ? 1 : 0.4

    Text {
      id: buttonText
      anchors.centerIn: parent
      text: button.label
      color: Colors.fg
      font.family: "JetBrainsMono Nerd Font"
      font.pixelSize: 9
    }

    MouseArea {
      id: buttonMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      enabled: button.enabled
      onClicked: button.clicked()
    }
  }
}
