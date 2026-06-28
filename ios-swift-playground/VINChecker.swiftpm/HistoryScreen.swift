import SwiftUI
import SwiftData

// 안드로이드 ui/history/HistoryScreen 대응.
// SwiftData @Query 로 최신순 정렬된 스캔 이력을 표시. 스와이프 삭제 + 전체 삭제 지원.
struct HistoryScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ScanResultModel.timestamp, order: .reverse) private var results: [ScanResultModel]

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    ContentUnavailableView(
                        "스캔 이력 없음",
                        systemImage: "clock",
                        description: Text("스캔을 완료하면 여기에 기록됩니다.")
                    )
                } else {
                    List {
                        ForEach(results) { r in
                            row(r)
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("이력")
            .toolbar {
                if !results.isEmpty {
                    Button("전체 삭제", role: .destructive, action: clearAll)
                }
            }
        }
    }

    private func row(_ r: ScanResultModel) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(r.fullBarcode).font(.system(.subheadline, design: .monospaced))
                Text(r.shortBarcode).font(.system(.caption, design: .monospaced)).foregroundStyle(.secondary)
                Text(r.timestamp.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2).foregroundStyle(.tertiary)
            }
            Spacer()
            Text(r.status == .match ? "일치" : "불일치")
                .font(.caption).bold()
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(r.status == .match ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                .foregroundStyle(r.status == .match ? Color.green : Color.red)
                .clipShape(Capsule())
        }
    }

    private func delete(_ offsets: IndexSet) {
        for i in offsets { context.delete(results[i]) }
        try? context.save()
    }

    private func clearAll() {
        for r in results { context.delete(r) }
        try? context.save()
    }
}
