import Foundation
import Security

/// Minimal Keychain wrapper for first-party credentials (OAuth tokens, server passwords).
enum KeychainStore {
    private static let service = "com.koma.reader.credentials"

    private static func baseQuery(forKey key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
    }

    static func string(forKey key: String) -> String? {
        var query = baseQuery(forKey: key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func set(_ value: String, forKey key: String) {
        let data = Data(value.utf8)
        let query = baseQuery(forKey: key)
        let attributes: [String: Any] = [kSecValueData as String: data]
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var insert = query
            insert[kSecValueData as String] = data
            insert[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(insert as CFDictionary, nil)
        }
    }

    static func remove(_ key: String) {
        SecItemDelete(baseQuery(forKey: key) as CFDictionary)
    }

    static func setSecret(_ value: String, forKey key: String) {
        if value.isEmpty {
            remove(key)
        } else {
            set(value, forKey: key)
        }
    }

    /// Reads a secret from Keychain, migrating and deleting any legacy UserDefaults copy.
    static func migratedString(forKey key: String) -> String {
        if let existing = string(forKey: key) { return existing }
        guard let legacy = UserDefaults.standard.string(forKey: key), !legacy.isEmpty else { return "" }
        set(legacy, forKey: key)
        UserDefaults.standard.removeObject(forKey: key)
        return legacy
    }
}
