import Foundation

struct UserAccount: Codable {
    let id: String // Firebase User ID ile eşleşir
    var balance: Double
    var currency: String // Örnek: "TRY", "USD"
}
