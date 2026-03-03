pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "./types.js" as Types

Singleton {
    id: root

    signal loaded()

    property bool isLoaded: false
    property bool periodicRefetch: false
    property int periodicRefetchInterval: 60 * 60 * 1000 // 1 hour

    property list<var> quotes: []
    property list<int> usedQuotes: []
    property string lastRawRequest: ""
    readonly property string cacheContent: cacheFile.text()

    onQuotesChanged: {
        root.usedQuotes = [];
        cacheFile.setText(root.quotes.map(quote => quote.text).join("\n\n"));
    }

    function fetchQuotes() {
        root.isLoaded = false;
        root.usedQuotes = [];
        root.quotes = [];
        process.running = true;
    }

    function getRandomQuote() {
        if (!root.isLoaded) {
            return "Loading...";
        }
        if (root.quotes.length > 0) {
            const randomIndex = Math.floor(Math.random() * root.quotes.length);
            return root.quotes[randomIndex].text;
        }
        return "";
    }
    /// Shuffles quotes that have been used to the back, don't use reactively
    function smartQuote() {
        if (!root.isLoaded) {
            return "Loading...";
        }
        const unusedQuotes = root.quotes.filter((quote) => !root.usedQuotes.includes(quote.idValue));
        // get random percentage, if above 75% return a random quote
        const percentage = Math.random() * 100;
        if (percentage > 75) {
            const quoteIndex = Math.floor(Math.random() * root.quotes.length);
            root.usedQuotes.push(root.quotes[quoteIndex].idValue);
            return root.quotes[quoteIndex].text;
        }
        if (unusedQuotes.length > 0) {
            const randomIndex = Math.floor(Math.random() * unusedQuotes.length);
            // add quote to usedQuotes
            root.usedQuotes.push(unusedQuotes[randomIndex].idValue);
            return unusedQuotes[randomIndex].text;
        }
        return getRandomQuote();
    }
    /// Splits the input text into quotes, splitting by empty lines
    function computeQuotes(text) {
        const lines = text.split("\n");
        root.quotes = [];
        let currentQuote = "";
        for (const line of lines) {
            if (line.trim().length === 0) {
                if (currentQuote) {
                    newQuote(currentQuote);
                    currentQuote = "";
                }
            } else if (!line.startsWith("#")) {
                currentQuote += (currentQuote ? "\n" : "") + line.trim();
            }
        }
        if (currentQuote) {
            newQuote(currentQuote);
        }
    }

    function newQuote(text) {
        const newQuote = new Types.Quote(text, root.quotes.length);
        root.quotes.push(newQuote);
    }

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

    FileView {
        id: cacheFile
        path: Qt.resolvedUrl(Config.cache)
        blockLoading: true
    }

    Timer {
        id: periodicRefetchTimer
        interval: root.periodicRefetchInterval
        running: root.periodicRefetch
        repeat: true
        onTriggered: {
            root.fetchQuotes();
        }
    }

    Process {
        id: process
        running: true
        command: ["curl", Config.link]
        stdout: StdioCollector {
            onStreamFinished: {
                const text = this.text
                if (text === root.lastRawRequest) {
                    console.info("No new quotes found.")
                    return
                }
                if (text === cacheContent) {
                    console.info("No new quotes found. Loading Cache...")
                    root.computeQuotes(cacheContent)
                    root.isLoaded = true
                    root.loaded()
                    return
                }
                console.info("Fetching quotes...")
                root.lastRawRequest = text
                root.computeQuotes(text)
                console.info(`Fetched ${root.quotes.length} quote${root.quotes.length !== 1 ? "s" : ""}.`)
                root.isLoaded = true
                root.loaded()
            }
        }
    }
}