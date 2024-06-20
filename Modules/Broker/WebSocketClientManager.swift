//
//  WebSocketClientManager.swift
//  Broker
//
//  Created by Beatriz on 23/05/2024.
//

import Combine
import Foundation

public class WebSocketClientManager: ObservableObject {
    @Published public var webSocketClient: WebSocketClient?
    @Published public var cardSessionId: String?
    public var cancellables = Set<AnyCancellable>()
    
    private var sendAPDUMessageCount = 0
    
    public init() {
        self.webSocketClient = WebSocketClient()
        subscribeToWebSocketMessages()
    }
    
    public func connect(to url: String) {
        webSocketClient?.connect(to: url)
    }
    
    public func send(_ jsonObject: Any, onSuccess: @escaping () -> Void) {
        webSocketClient?.send(jsonObject, onSuccess: onSuccess)
    }
    
    public func send(_ message: String, onSuccess: @escaping () -> Void) {
        webSocketClient?.socket.write(string: message)
        onSuccess()
    }
    
    private func subscribeToWebSocketMessages() {
        webSocketClient?.messagePublisher
            .sink { [weak self] message in
                self?.handleWebSocketMessage(message)
            }
            .store(in: &cancellables)
    }
    
    private func handleWebSocketMessage(_ message: String) {
        guard let data = message.data(using: .utf8) else {
            print("Failed to convert message to data.")
            return
        }
        
        do {
            if let jsonArray = try JSONSerialization.jsonObject(with: data, options: []) as? [Any],
               jsonArray.count > 2,
               let messageDict = jsonArray[0] as? [String: Any],
               let messageType = messageDict["type"] as? String, messageType == "sendAPDU",
               let payload = messageDict["payload"] as? String,
               let correlationId = jsonArray[2] as? String {
                
                print("Received sendAPDU message with payload: \(payload) and correlationId: \(correlationId)")
                
                sendAPDUMessageCount += 1
                
                if (sendAPDUMessageCount == 1) {
                    NotificationCenter.default.post(name: .didReceiveSendAPDU, object: ["payload": payload, "correlationId": correlationId])
                } else if (sendAPDUMessageCount == 2) {
                    NotificationCenter.default.post(name: .didReceiveSecondSendAPDU, object: ["payload": payload, "correlationId": correlationId])
                }
            }
        } catch {
            print("Failed to parse JSON with error: \(error)")
        }
    }
}

extension Notification.Name {
    static let didReceiveSendAPDU = Notification.Name("didReceiveSendAPDU")
    static let didReceiveSecondSendAPDU = Notification.Name("didReceiveSecondSendAPDU")
}

public class MockWebSocketClientManager: WebSocketClientManager {
    public override init() {
    }
}
