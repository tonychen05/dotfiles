import QtQuick
import qs.modules

Rectangle {
  id: root

  default property alias content: contentItem.data
  property alias hovered: mouseArea.containsMouse

  signal clicked(var mouse)
  signal wheel(var wheel)

  color:          hovered ? Colors.surface : Colors.bg
  radius:         8
  border.width:   1
  border.color:   Colors.border
  implicitHeight: 26
  implicitWidth:  contentItem.implicitWidth + 20

  Behavior on color { ColorAnimation { duration: 100 } }

  Item {
    id: contentItem
    anchors.centerIn: parent
    implicitWidth:  childrenRect.width
    implicitHeight: childrenRect.height
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    onClicked: (mouse) => root.clicked(mouse)
    onWheel:   (wheel) => root.wheel(wheel)
  }
}
