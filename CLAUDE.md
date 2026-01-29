# 排队管理系统 - SwiftUI App

macOS 店员排队管理界面，与 FastAPI 后端通信。

## Commands
- Build: `swift build`
- Run: `swift run OliviaClaudeClient` (opens GUI window)
- Test: `swift test`

## Architecture
- SwiftUI app with native macOS window
- Entry point: Sources/OliviaClaudeApp.swift
- Main view: Sources/ContentView.swift
- Data models: Sources/Models.swift
- Queue table: Sources/QueueTable.swift
- Uses async/await with URLSession
- Targets macOS 14+

## 功能
- 显示当前叫号（大号码显示）
- 队列列表（号码、姓名、状态）
- 操作按钮：叫号、完成服务、跳过
- 等待人数统计

## API Integration
- Backend runs at http://localhost:8000
- Health check: GET /health
- Queue list: GET /queue/list
- Call next: POST /queue/call-next
- Complete service: PATCH /queue/{id}/complete
- Skip: PATCH /queue/{id}/skip
