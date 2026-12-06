import SwiftUI

struct AzkarView: View {
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    Text("أذكار بعد الصلاة").font(.system(size: 26, weight: .bold)).frame(maxWidth: .infinity, alignment: .leading)
                    Card {
                        VStack(spacing: 10) {
                            ForEach(duaLines, id: \.self) {
                                Text($0).font(.custom("Geeza Pro", size: 21)).lineSpacing(9).multilineTextAlignment(.center).frame(maxWidth: .infinity)
                            }
                        }
                    }
                    Text("تأكد من النص من مصحفك وكتب الأذكار.").font(.footnote).foregroundColor(Theme.mute)
                }
                .padding(16)
            }
        }
        .foregroundColor(.white)
    }
}
