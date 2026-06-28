import SwiftUI
import SwiftData

// 안드로이드 ui/settings/SettingsScreen + ui/codesetting 통합 대응.
// - 소리/진동 토글 (@AppStorage → UserDefaults, AppSettings 엔티티 대응)
// - REGION 코드(3자리) 추가/삭제 (CodeSetting REGION 대응)
struct SettingsScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \RegionCodeModel.code) private var regionCodes: [RegionCodeModel]
    @AppStorage("soundEnabled") private var soundEnabled = true
    @AppStorage("hapticEnabled") private var hapticEnabled = true
    @State private var newCode = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("피드백") {
                    Toggle("소리", isOn: $soundEnabled)
                    Toggle("진동", isOn: $hapticEnabled)
                }

                Section {
                    ForEach(regionCodes) { rc in
                        Text(rc.code).font(.system(.body, design: .monospaced))
                    }
                    .onDelete(perform: deleteCodes)

                    HStack {
                        TextField("예: ABC", text: $newCode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .font(.system(.body, design: .monospaced))
                        Button("추가", action: addCode)
                            .disabled(normalizedNewCode.count != 3)
                    }
                } header: {
                    Text("REGION 코드 (3자리)")
                } footer: {
                    Text("FULL 바코드는 등록된 3자리 REGION 코드로 시작합니다. SHORT 바코드는 REGION 접두사가 없습니다.\n매칭 규칙: FULL의 앞 3자리를 뺀 값 == SHORT 이면 일치(MATCH).")
                }
            }
            .navigationTitle("설정")
            .toolbar { EditButton() }
        }
    }

    private var normalizedNewCode: String {
        newCode.uppercased().trimmingCharacters(in: .whitespaces)
    }

    private func addCode() {
        let code = normalizedNewCode
        guard code.count == 3 else { return }
        if !regionCodes.contains(where: { $0.code == code }) {
            context.insert(RegionCodeModel(code: code))
            try? context.save()
        }
        newCode = ""
    }

    private func deleteCodes(_ offsets: IndexSet) {
        for i in offsets { context.delete(regionCodes[i]) }
        try? context.save()
    }
}
