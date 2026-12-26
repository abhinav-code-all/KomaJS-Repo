import Foundation

/// Shared URL and host checks used by remote fetchers.
public enum NetworkSecurity {
    public static func hasWebScheme(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        return scheme == "http" || scheme == "https"
    }

    public static func isLocalOrPrivateHost(_ rawHost: String) -> Bool {
        var host = rawHost.lowercased()
        if host.hasPrefix("["), host.hasSuffix("]") {
            host = String(host.dropFirst().dropLast())
        }
        if host == "localhost" || host.hasSuffix(".local") || host == "::1" {
            return true
        }
        if host.hasPrefix("fe80:") || host.hasPrefix("fc") || host.hasPrefix("fd") {
            return true
        }
        let parts = host.split(separator: ".").compactMap { Int($0) }
        guard parts.count == 4, parts.allSatisfy({ (0...255).contains($0) }) else { return false }
        switch parts[0] {
        case 10, 127, 169:
            return true
        case 172:
            return (16...31).contains(parts[1])
        case 192:
            return parts[1] == 168
        default:
            return false
        }
    }

    /// HTTPS is required for remote hosts; plain HTTP is only tolerated on local/LAN servers.
    public static func isSecureRemoteURL(_ url: URL) -> Bool {
        guard hasWebScheme(url), let host = url.host, !host.isEmpty else { return false }
        if url.scheme?.lowercased() == "https" { return true }
        return isLocalOrPrivateHost(host)
    }
}
