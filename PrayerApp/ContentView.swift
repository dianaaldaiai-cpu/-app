import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: AppStore
    @State private var reminder: PrayerEvent?
    private let poll = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            TabView {
                TodayView().tabItem { Label("اليوم", systemImage: "moon.stars") }
                AzkarView().tabItem { Label("الأذكار", systemImage: "book") }
                SettingsView().tabItem { Label("الإعدادات", systemImage: "gearshape") }
            }
            .tint(Theme.gold)
            if let r = reminder {
                ReminderView(event: r) { reminder = nil }
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .onReceive(poll) { now in check(now) }
        .onAppear { check(Date()) }
        .animation(.easeInOut, value: reminder)
    }

    /// Full-screen nag whenever the app is open and the current prayer isn't marked as prayed.
    private func check(_ now: Date) {
        guard reminder == nil, now > store.snoozedUntil,
              let cur = store.state(at: now).current,
              now.timeIntervalSince(cur.at) < 60 * 60,
              !store.done.contains(cur.id) else { return }
        reminder = cur
    }
}

struct ReminderView: View {
    @EnvironmentObject var store: AppStore
    let event: PrayerEvent
    let close: () -> Void
    @State private var prayed = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    if !prayed {
                        Spacer(minLength: 80)
                        Text("روح صلّ يا حلو").font(.system(size: 40, weight: .bold)).foregroundColor(Theme.gold)
                        Text("حان وقت صلاة \(event.prayer.name)").font(.title2.bold())
                        Text("قم توضأ، والباقي يقدر ينتظر.").foregroundColor(Theme.mute)
                        Button { withAnimation { prayed = true }; store.markDone(event.id) } label: {
                            Text("صليت الحمد لله").frame(maxWidth: .infinity).padding().background(Theme.gold)
                                .foregroundColor(.black).font(.headline).clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        Button {
                            store.snoozedUntil = Date().addingTimeInterval(300); close()
                        } label: {
                            Text("ذكرني بعد 5 دقائق").frame(maxWidth: .infinity).padding().background(Theme.card2)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    } else {
                        Spacer(minLength: 50)
                        Text("تقبل الله منك. قل بعد الصلاة:").font(.title3.bold())
                        ForEach(duaLines, id: \.self) { Text($0).font(.custom("Geeza Pro", size: 22)).multilineTextAlignment(.center).lineSpacing(10) }
                        Button { close() } label: {
                            Text("خلصت").frame(maxWidth: .infinity).padding().background(Theme.gold)
                                .foregroundColor(.black).font(.headline).clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(24)
                .foregroundColor(.white)
            }
        }
    }
}

let duaLines = [
    "أَسْتَغْفِرُ اللَّهَ (ثلاث مرات)",
    "اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ",
    "اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ",
    "سُبْحَانَ اللَّهِ (33)، الْحَمْدُ لِلَّهِ (33)، اللَّهُ أَكْبَرُ (33)",
    "لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ",
]
