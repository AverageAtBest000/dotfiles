import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

ShellRoot {
  SystemClock { id: clock; precision: SystemClock.Minutes }

  Variants {
    model: Quickshell.screens
    PanelWindow {
      required property var modelData
      screen: modelData
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.namespace: "desktop-clock"
      exclusionMode: ExclusionMode.Ignore
      color: "transparent"
      anchors.top: true
      margins.top: 0
      implicitWidth: 1000
      implicitHeight: 260

      Column {
        anchors.centerIn: parent
        spacing: 8
        // Day name: plain white, no glow
        Item {
          anchors.horizontalCenter: parent.horizontalCenter
          width: day.implicitWidth
          height: day.implicitHeight

          Text {
            id: day
            text: Qt.formatDateTime(clock.date, "dddd").toUpperCase()
            font.family: "Anurati"; font.pixelSize: 96; font.letterSpacing: 14
            color: "white"
          }

          // texture of the text shape, used for the glow and as the gradient mask
          ShaderEffectSource {
            id: dayShape
            anchors.fill: parent
            sourceItem: day
            hideSource: true
            visible: false
          }

          Rectangle {
            id: dayGradient
            anchors.fill: parent
            visible: false
            layer.enabled: true
            gradient: Gradient {
              orientation: Gradient.Horizontal
              GradientStop { position: 0.0; color: "white" }
              GradientStop { position: 1.0; color: "white" }
            }
          }

          // gradient text
          MultiEffect {
            anchors.fill: parent
            source: dayGradient
            maskEnabled: true
            maskSource: dayShape
          }
        }
        Text {
          id: dateText
          anchors.horizontalCenter: parent.horizontalCenter
          text: Qt.formatDateTime(clock.date, "dd MMM yyyy").toUpperCase()
          font.pixelSize: 26; font.letterSpacing: 6; color: "white"
          font.weight: Font.Bold
        }
        Text {
          id: timeText
          anchors.horizontalCenter: parent.horizontalCenter
          text: "- " + Qt.formatDateTime(clock.date, "hh:mm AP") + " -"
          font.pixelSize: 26; font.letterSpacing: 6; color: "white"
          font.weight: Font.Bold
        }
      }
    }
  }
}
