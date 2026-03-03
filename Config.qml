pragma Singleton
import Quickshell
import QtQuick

Singleton {
    property string link: "https://gist.githubusercontent.com/E3nviction/c5d74188913b06b48b908446715a4ccf/raw/44c2a171da1dabeae6d7ec4598fc0039b6b01d17/Default"

    property string cache: "./cache.txt"

    property var theme: QtObject {
        property string style: "light"
        property int fontSize: 14
        property int maxWidth: 400
        property int margin: 35
    }
}