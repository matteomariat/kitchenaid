import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    var email: String
    var name: String?
    var createdAt: Date
    
    init(id: UUID, email: String, name: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.name = name
        self.createdAt = createdAt
    }
}
