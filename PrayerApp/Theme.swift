import SwiftUI

enum Theme {
    static let bg = Color(red: 0.04, green: 0.07, blue: 0.14)
    static let sky = Color(red: 0.08, green: 0.13, blue: 0.29)
    static let card = Color(red: 0.07, green: 0.11, blue: 0.20)
    static let card2 = Color(red: 0.09, green: 0.14, blue: 0.27)
    static let line = Color(red: 0.14, green: 0.20, blue: 0.35)
    static let gold = Color(red: 0.91, green: 0.73, blue: 0.36)
    static let ok = Color(red: 0.50, green: 0.85, blue: 0.80)
    static let mute = Color(red: 0.60, green: 0.65, blue: 0.76)
    static let background = LinearGradient(colors: [sky, bg], startPoint: .top, endPoint: .bottom)
}

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.line))
            .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

func timeText(_ d: Date, tz: TimeZone) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ar_SA@numbers=latn")
    f.timeZone = tz
    f.dateFormat = "h:mm a"
    return f.string(from: d)
}
