extension Int {
    var daysPluralized: String {
        let last = self % 10
        let tens = self % 100
        let form: String
        if (11...14).contains(tens) {
            form = TranslateConstant.dayPluralizeZeroAndMany
        } else if last == 1 {
            form = TranslateConstant.dayPluralizeOne
        } else if (2...4).contains(last) {
            form = TranslateConstant.dayPluralizeFew
        } else {
            form = TranslateConstant.dayPluralizeZeroAndMany
        }
        return "\(self) \(form)"
    }
}

