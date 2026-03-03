class Quote {
    constructor(text, idValue) {
        this.text = text
        this.idValue = idValue
    }

    toString() {
        return `[${this.idValue}] ${this.text}`
    }
}