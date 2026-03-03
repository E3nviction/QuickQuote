import Quickshell
import Quickshell.Wayland
import QtQuick

Variants {
    id: root
    model: Quickshell.screens

    PanelWindow {
        id: panelWindow
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        required property var modelData
        screen: modelData

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusiveZone: -1

        color: "transparent"

        Item {
            anchors {
                left: parent.left
                bottom: parent.bottom
                margins: Config.theme.margin
            }
            height: textElement.contentHeight
            Text {
                id: textElement
                renderType: Text.NativeRendering
                renderTypeQuality: Text.VeryHighRenderTypeQuality
                color: Config.theme.style == "dark" ? "#000000" : "#FFFFFF"
                width: Config.theme.maxWidth
                font.pixelSize: Config.theme.fontSize
                wrapMode: Text.WordWrap
                text: ""
                Connections {
                    target: QuickQuote
                    function onLoaded() {
                        textElement.text = QuickQuote.smartQuote()
                    }
                }
            }
        }
    }
}