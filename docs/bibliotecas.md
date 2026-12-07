# Bibliotecas

Uma dependência de terceiros, fixada por versão exata e pela revisão no `Package.resolved`.

| Pacote | Versão | Para quê |
|---|---|---|
| [Sparkle](https://sparkle-project.org) | 2.10.1 (`exactVersion` no `project.yml`) | Atualização automática assinada |

Frameworks da Apple: SwiftUI, AppKit, Charts, Observation, IOKit, WidgetKit, UserNotifications, ServiceManagement, AppIntents, UniformTypeIdentifiers, `os` (log unificado) e SQLite3 (`libsqlite3`).

Ferramentas de desenvolvimento: XcodeGen (projeto, versão e SHA-256 fixos no CI), swift-format (`.swift-format`), SwiftLint (`.swiftlint.yml`) e CodeQL (`.github/workflows/codeql.yml`).

Para atualizar o Sparkle, siga [DEVELOPMENT.md](DEVELOPMENT.md#compilar): mude o `exactVersion`, resolva os pacotes e confira a revisão no `Package.resolved`.
