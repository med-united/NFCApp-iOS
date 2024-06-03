//
//  WebSocketClientManager.swift
//  Broker
//
//  Created by Beatriz on 23/05/2024.
//

import Combine

public class WebSocketClientManager: ObservableObject {
    @Published public var webSocketClient: WebSocketClient?
    @Published public var cardSessionId: String?
    
    public init() {
        self.webSocketClient = WebSocketClient()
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
}

public class MockWebSocketClientManager: WebSocketClientManager {
    public override init() {
    }
}
