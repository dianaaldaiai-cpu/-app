import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: AppStore
    @State private var verseIndex = 0

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            let now = ctx.date
            let st = store.state(at: now)
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        header(now)
                        ring(st, now)
                        verseCard(st, now)
                        timesCard(st, now)
                    }
                    .padding(16)
                }
            }
            .foregroundColor(.white)
        }
    }

    private func header(_ now: Date) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("صلّ يا حلو").font(.system(size: 26, weight: .bold))
                Text(hijri(now)).font(.footnote).foregroundColor(Theme.mute)
            }
            Spacer()
            Text(store.place.name).font(.footnote).foregroundColor(Theme.mute)
                .padding(.horizontal, 12).padding(.vertical, 4)
                .background(Theme.card2).clipShape(Capsule())
        }
    }

    private func hijri(_ d: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .islamicUmmAlQura)
        f.locale = Locale(identifier: "ar_SA@numbers=latn")
        f.dateFormat = "EEEE، d MMMM y"
        return f.string(from: d)
    }

    private func ring(_ st: PrayerState, _ now: Date) -> some View {
        let total = st.next.at.timeIntervalSince(st.prev.at)
        let p = min(1, max(0, now.timeIntervalSince(st.prev.at) / total))
        let s = max(0, Int(st.next.at.timeIntervalSince(now)))
        return ZStack {
            Circle().stroke(Theme.line, lineWidth: 7)
            Circle().trim(from: 0, to: p).stroke(Theme.gold, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                Text("الصلاة الجاية").font(.caption).foregroundColor(Theme.mute)
                Text(st.next.prayer.name).font(.system(size: 30, weight: .bold)).foregroundColor(Theme.gold)
                Text(String(format: "%02d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60))
                    .font(.system(size: 34, weight: .bold).monospacedDigit())
                Text(timeText(st.next.at, tz: store.tz)).font(.footnote).foregroundColor(Theme.mute)
            }
        }
        .frame(width: 236, height: 236)
        .padding(.vertical, 6)
    }

    private func verseCard(_ st: PrayerState, _ now: Date) -> some View {
        let key: String = {
            if let c = st.current, now.timeIntervalSince(c.at) < 90 * 60 { return c.prayer.rawValue }
            return st.next.prayer.rawValue
        }()
        var list = allVerses.filter { $0.tags.contains(key) }
        if Calendar.current.component(.weekday, from: now) == 6 {
            list.insert(Verse(surah: "الكهف", ayah: "سورة كاملة", text: "", why: "اليوم جمعة، والسنة قراءة سورة الكهف فيه.", tags: []), at: 0)
        }
        let v = list[verseIndex % max(1, list.count)]
        return Card {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("اقرأ الحين").font(.headline)
                    Spacer()
                    Button("غيرها") { verseIndex += 1 }.font(.footnote).foregroundColor(.white)
                        .padding(.horizontal, 12).padding(.vertical, 6).background(Theme.card2).clipShape(Capsule())
                }
                Text("سورة \(v.surah) • \(v.ayah)").font(.footnote).foregroundColor(Theme.gold)
                Text(v.text.isEmpty ? "اقرأها كاملة من مصحفك" : v.text)
                    .font(.custom("Geeza Pro", size: 22)).lineSpacing(10)
                Text(v.why).font(.footnote).foregroundColor(Theme.mute)
            }
        }
    }

    private func timesCard(_ st: PrayerState, _ now: Date) -> some View {
        Card {
            VStack(spacing: 0) {
                Text("مواقيت اليوم").font(.headline).frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 6)
                ForEach(st.today) { e in
                    HStack {
                        Text(e.prayer.name).fontWeight(st.current?.id == e.id ? .bold : .regular)
                            .foregroundColor(st.current?.id == e.id ? Theme.gold : .white)
                        Spacer()
                        Text(timeText(e.at, tz: store.tz)).foregroundColor(Theme.mute).monospacedDigit()
                        if e.prayer.isPrayer && e.at <= now {
                            Button(store.done.contains(e.id) ? "✓ صليت" : "صليت؟") {
                                if store.done.contains(e.id) { store.done.remove(e.id) } else { store.markDone(e.id) }
                            }
                            .font(.footnote.bold())
                            .foregroundColor(store.done.contains(e.id) ? .black : .white)
                            .frame(width: 80).padding(.vertical, 5)
                            .background(store.done.contains(e.id) ? Theme.ok : Theme.card2)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else {
                            Color.clear.frame(width: 80, height: 1)
                        }
                    }
                    .padding(.vertical, 8)
                    Divider().background(Theme.line)
                }
            }
        }
    }
}
