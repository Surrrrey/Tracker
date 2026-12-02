extension Int {
    var daysPluralized: String {
        let last = self % 10
        let tens = self % 100
        let form: String
        if (11...14).contains(tens) {
            form = "дней"
        } else if last == 1 {
            form = "день"
        } else if (2...4).contains(last) {
            form = "дня"
        } else {
            form = "дней"
        }
        return "\(self) \(form)"
    }
}

