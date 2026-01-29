import SwiftUI

struct ContentView: View {
    @State private var queueList: [QueueEntry] = []
    @State private var isLoading = false
    @State private var apiStatus = "Checking..."
    @State private var errorMessage: String?

    private let baseURL = "http://localhost:8000"

    private var currentServing: QueueEntry? {
        queueList.first { $0.status == .serving }
    }

    private var waitingCount: Int {
        queueList.filter { $0.status == .waiting }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("排队管理系统")
                    .font(.title.bold())
                Spacer()
                Circle()
                    .fill(apiStatus == "healthy" ? .green : .red)
                    .frame(width: 12, height: 12)
                Text(apiStatus == "healthy" ? "已连接" : "离线")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.bar)

            Divider()

            if let error = errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.orange)
                    Text(error)
                        .foregroundStyle(.secondary)
                    Text("请确保后端 API 已启动: http://localhost:8000")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 16) {
                    // Current Serving Number - Large Display
                    VStack(spacing: 8) {
                        Text("当前叫号")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        if let serving = currentServing {
                            Text("\(serving.number)")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundStyle(.blue)
                            Text(serving.name)
                                .font(.title2)
                                .foregroundStyle(.primary)
                        } else {
                            Text("--")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundStyle(.gray)
                            Text("暂无服务")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                    .padding(.top, 16)

                    // Action Buttons
                    HStack(spacing: 16) {
                        Button(action: { Task { await callNext() } }) {
                            Label("叫号", systemImage: "megaphone.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        .controlSize(.large)

                        Button(action: { Task { await completeService() } }) {
                            Label("完成服务", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .controlSize(.large)
                        .disabled(currentServing == nil)

                        Button(action: { Task { await skipCurrent() } }) {
                            Label("跳过", systemImage: "forward.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                        .controlSize(.large)
                        .disabled(currentServing == nil)
                    }
                    .padding(.horizontal)

                    // Queue List
                    VStack(alignment: .leading, spacing: 8) {
                        Text("队列列表")
                            .font(.headline)
                            .padding(.horizontal)

                        if isLoading {
                            ProgressView("加载中...")
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            QueueTable(entries: queueList)
                        }
                    }
                    .frame(maxHeight: .infinity)

                    // Footer - Waiting Count
                    HStack {
                        Image(systemName: "person.3.fill")
                            .foregroundStyle(.blue)
                        Text("等待人数: ")
                            .foregroundStyle(.secondary)
                        Text("\(waitingCount)")
                            .font(.title2.bold())
                            .foregroundStyle(.blue)
                        Spacer()
                        Button(action: { Task { await loadData() } }) {
                            Label("刷新", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .background(.bar)
                }
            }
        }
        .task {
            await loadData()
        }
    }

    private func loadData() async {
        isLoading = true
        errorMessage = nil

        // Check health
        do {
            let url = URL(string: "\(baseURL)/health")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let health = try JSONDecoder().decode(HealthResponse.self, from: data)
            apiStatus = health.status
        } catch {
            apiStatus = "offline"
            errorMessage = "无法连接到 API"
            isLoading = false
            return
        }

        // Fetch queue list
        do {
            let url = URL(string: "\(baseURL)/queue/list")!
            let (data, _) = try await URLSession.shared.data(from: url)
            queueList = try JSONDecoder().decode([QueueEntry].self, from: data)
        } catch {
            errorMessage = "获取队列失败"
        }

        isLoading = false
    }

    private func callNext() async {
        do {
            var request = URLRequest(url: URL(string: "\(baseURL)/queue/call-next")!)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            let _ = try await URLSession.shared.data(for: request)
            await loadData()
        } catch {
            errorMessage = "叫号失败"
        }
    }

    private func completeService() async {
        guard let serving = currentServing else { return }
        do {
            var request = URLRequest(url: URL(string: "\(baseURL)/queue/\(serving.id)/complete")!)
            request.httpMethod = "PATCH"
            let _ = try await URLSession.shared.data(for: request)
            await loadData()
        } catch {
            errorMessage = "完成服务失败"
        }
    }

    private func skipCurrent() async {
        guard let serving = currentServing else { return }
        do {
            var request = URLRequest(url: URL(string: "\(baseURL)/queue/\(serving.id)/skip")!)
            request.httpMethod = "PATCH"
            let _ = try await URLSession.shared.data(for: request)
            await loadData()
        } catch {
            errorMessage = "跳过失败"
        }
    }
}

#Preview {
    ContentView()
}
