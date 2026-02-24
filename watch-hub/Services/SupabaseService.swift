import Foundation
@preconcurrency import Auth

enum SupabaseService {
    private static let supabaseURL = "https://pfbvuxdudyyjcmbbhcli.supabase.co"
    private static let anonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBmYnZ1eGR1ZHl5amNtYmJoY2xpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE4OTQ5NzcsImV4cCI6MjA4NzQ3MDk3N30.tLKKVM1WudjEiRTpY0RJSKBgPKTTgkQ4jP0uxaXKoLU"

    static let client: AuthClient = {
        let url = URL(string: "\(supabaseURL)/auth/v1")!
        let headers = ["apikey": anonKey, "Authorization": "Bearer \(anonKey)"]
        let localStorage = AuthClient.Configuration.defaultLocalStorage
        return AuthClient(
            url: url,
            headers: headers,
            flowType: .pkce,
            localStorage: localStorage,
            logger: nil
        )
    }()
}
