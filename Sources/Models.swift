import Foundation

enum QueueStatus: String, Codable {
    case waiting = "waiting"
    case serving = "serving"
    case completed = "completed"
    case skipped = "skipped"

    var displayName: String {
        switch self {
        case .waiting: return "等待中"
        case .serving: return "服务中"
        case .completed: return "已完成"
        case .skipped: return "已跳过"
        }
    }
}

struct QueueEntry: Codable, Identifiable {
    let id: Int
    let number: Int
    let name: String
    let status: QueueStatus
}

struct HealthResponse: Codable {
    let status: String
}
