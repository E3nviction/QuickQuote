import Quickshell
import Quickshell.Io
import QtQuick

Item {
    id: root

    property int pixelSize: 16

    property var onQuoteFetched: (text) => textElement.text = text
    property var quotePath: "message"
    property var quotePage: "https://techy-api.vercel.app/api/json"
    property string quote: ""

    height: textElement.contentHeight

    function fetchGetQuote(path, page, callback) {
        fetchGetProcess.exec({command: ["curl", page]})
        fetchGetProcess.callback = [callback, path]
    }

    function jsonPath(obj, path) {
        if (!obj || !path)
            return undefined

        return path.split(".").reduce((acc, key) => {
            if (acc === undefined || acc === null)
                return undefined
            return acc[key]
        }, obj)
    }

    Process {
        id: fetchGetProcess
        command: ["echo", ""]
        property var callback: [(text) => {}, ""]
        stdout: StdioCollector {
            onStreamFinished: {
                const text = this.text
                if (fetchGetProcess.callback) {
                    const json = JSON.parse(text)
                    const path = fetchGetProcess.callback[1]
                    fetchGetProcess.callback[0](jsonPath(json, path))
                }
            }
        }
    }

    Timer {
        id: periodicRefetchTimer
        interval: 10*60*1000 // 10 minutes
        running: true
        repeat: true
        onTriggered: {
            QuickQuote.fetchGetQuote(root.quotePath, root.quotePage, root.onQuoteFetched)
        }
        Component.onCompleted: {
            QuickQuote.fetchGetQuote(root.quotePath, root.quotePage, root.onQuoteFetched)
        }
    }

    Text {
        id: textElement
        renderType: Text.NativeRendering
        renderTypeQuality: Text.VeryHighRenderTypeQuality
        color: Config.theme.style == "dark" ? "#000000" : "#FFFFFF"
        width: parent.width
        font.pixelSize: parent.pixelSize
        wrapMode: Text.WordWrap
        text: "Waw"
    }
}