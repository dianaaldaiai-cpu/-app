import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @StateObject private var loc = LocationService()
    @State private var lat = ""
    @State private var lng = ""
    @State private var msg = ""

    var body: some View {
        NavigationView {
            Form {
                Section("موقعك") {
                    Text(store.place.name)
                    Button("حدد موقعي") { loc.request() }
                    if !loc.message.isEmpty { Text(loc.message).font(.footnote).foregroundColor(Theme.gold) }
                    TextField("خط العرض (مثال 31.95)", text: $lat).keyboardType(.numbersAndPunctuation)
                    TextField("خط الطول (مثال 35.93)", text: $lng).keyboardType(.numbersAndPunctuation)
                    Button("طبّق إحداثياتي") {
                        if let a = Double(lat), let b = Double(lng), abs(a) <= 66, abs(b) <= 180 {
                            store.place = Place(lat: a, lng: b, name: "موقعي"); msg = "تم تطبيق موقعك."
                        } else { msg = "اكتب خط عرض بين -66 و 66، وخط طول بين -180 و 180." }
                    }
                    if !msg.isEmpty { Text(msg).font(.footnote).foregroundColor(Theme.gold) }
                }
                Section("طريقة الحساب") {
                    Picker("الطريقة", selection: $store.method) {
                        ForEach(Method.allCases) { Text($0.title).tag($0) }
                    }
                }
                Section("تعديل الأوقات بالدقائق") {
                    ForEach([Prayer.fajr, .dhuhr, .asr, .maghrib, .isha]) { p in
                        Stepper(value: Binding(get: { store.offsets[p.rawValue] ?? 0 },
                                               set: { store.offsets[p.rawValue] = $0 }), in: -30...30) {
                            HStack { Text(p.name); Spacer(); Text("\(store.offsets[p.rawValue] ?? 0) د").foregroundColor(Theme.mute) }
                        }
                    }
                }
                Section("التنبيهات") {
                    Button("فعّل الإشعارات") { Notifier.shared.requestPermission { _ in store.reschedule() } }
                    Button("جرّب إشعار بعد 5 ثواني") { Notifier.shared.sendTest() }
                }
            }
            .navigationTitle("الإعدادات")
            .onAppear {
                loc.onPlace = { store.place = $0 }
                lat = String(format: "%.4f", store.place.lat); lng = String(format: "%.4f", store.place.lng)
            }
            .onChange(of: store.place) { p in lat = String(format: "%.4f", p.lat); lng = String(format: "%.4f", p.lng) }
        }
        .navigationViewStyle(.stack)
    }
}
