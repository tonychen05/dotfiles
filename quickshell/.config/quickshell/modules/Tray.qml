import Quickshell
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import qs.modules

// Note: the QML-exported type for tray entries is SystemTrayItem,
// not StatusNotifierItem (that's only the internal C++ class name).

Rectangle {
  color:          Colors.bg
  radius:         8
  border.width:   1
  border.color:   Colors.border
  implicitHeight: 26
  implicitWidth:  row.implicitWidth + 16

  RowLayout {
    id: row
    anchors.centerIn: parent
    spacing: 6

    Repeater {
      model: SystemTray.items

      delegate: Item {
        required property SystemTrayItem modelData

        implicitWidth:  16
        implicitHeight: 16

        Image {
          anchors.fill: parent
          source: modelData.icon
          smooth: true
        }

        MouseArea {
          anchors.fill: parent
          acceptedButtons: Qt.LeftButton | Qt.RightButton
          onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
              if (modelData.hasMenu) {
                const position = QsWindow.itemPosition(parent)
                modelData.display(QsWindow.window, position.x, position.y + parent.height)
              }
              return
            }

            modelData.activate()
          }
        }
      }
    }
  }
}
