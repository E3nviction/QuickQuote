import Quickshell
import Quickshell.Io
import QtQuick

Item {
    id: root

    property int pixelSize: 16

    property var onQuoteFetched: (text) => textElement.text = text
    property string quoteApiType: "json" // json, text
    property string quotePath: "message"
    property string quoteHeaders: ""
    property string quotePage: "https://techy-api.vercel.app/api/json"
    property string quote: ""

    height: textElement.contentHeight

    function fetchGetQuote(path, page, callback, headers) {
        fetchGetProcess.exec({command: ["curl", "-H", headers, page]})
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
                    if (root.quoteApiType === "json") {
                        const json = JSON.parse(text)
                        const path = fetchGetProcess.callback[1]
                        fetchGetProcess.callback[0](jsonPath(json, path))
                    } else {
                        fetchGetProcess.callback[0](text)
                    }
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
            fetchGetQuote(root.quotePath, root.quotePage, root.onQuoteFetched, root.quoteHeaders)
        }
        Component.onCompleted: {
            fetchGetQuote(root.quotePath, root.quotePage, root.onQuoteFetched, root.quoteHeaders)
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