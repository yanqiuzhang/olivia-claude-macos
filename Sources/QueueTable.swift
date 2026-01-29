import SwiftUI

struct QueueTable: View {
    let entries: [QueueEntry]

    var body: some View {
        Table(entries) {
            TableColumn("号码") { entry in
                Text("\(entry.number)")
                    .font(.headline)
                    .monospacedDigit()
            }
            .width(60)

            TableColumn("姓名", value: \.name)
                .width(min: 100, ideal: 150)

            TableColumn("状态") { entry in
                StatusBadge(status: entry.status)
            }
            .width(80)
        }
    }
}

struct StatusBadge: View {
    let status: QueueStatus

    var backgroundColor: Color {
        switch status {
        case .waiting: return .gray
        case .serving: return .blue
        case .completed: return .green
        case .skipped: return .orange
        }
    }

    var body: some View {
        Text(status.displayName)
            .font(.caption.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .clipShape(Capsule())
    }
}
