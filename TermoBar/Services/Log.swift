import os

/// Canais do log unificado (Console.app, `log stream --predicate 'subsystem == "br.com.gbrlrg.termobar"'`).
enum Log {
    private static let subsystem = "br.com.gbrlrg.termobar"

    static let history = Logger(subsystem: subsystem, category: "history")
    static let notifications = Logger(subsystem: subsystem, category: "notifications")
    static let system = Logger(subsystem: subsystem, category: "system")
    /// Cada registro do monitor, só em Debug e com `TERMOBAR_LOG=1`.
    static let sampling = Logger(subsystem: subsystem, category: "sampling")
}
