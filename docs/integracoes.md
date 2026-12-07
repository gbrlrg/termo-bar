# Integrações

O TermoBar não tem servidor nem conta. Tudo o que ele lê vem do próprio Mac; a única conexão de rede é a busca por atualizações.

| Integração | Entra por | Para quê | Sem ela |
|---|---|---|---|
| Sparkle e GitHub Releases | `Services/Updater.swift`, `SUFeedURL` e `SUPublicEDKey` no `project.yml` | Atualização automática pelo `appcast.xml` anexado à versão mais recente, com assinatura EdDSA conferida | O app não se atualiza sozinho |
| IOKit HID (sensores) | `Hardware/TemperatureSensors.swift` | Temperatura do die do chip | Sem temperatura |
| AppleSMC | `Hardware/FanReader.swift`, `Hardware/Bridging.h` | Rotação das ventoinhas | Sem ventoinha (o MacBook Air não tem) |
| IOReport e IORegistry | `Hardware/GPUSampler.swift`, `Hardware/BatteryReader.swift` | Energia da GPU e estado da bateria | Sem GPU por app e sem bateria |
| `proc_pid_rusage` e `proc_pidinfo` | `Hardware/EnergySampler.swift`, `Hardware/ProcessInspector.swift` | Energia de CPU por processo e o app responsável | Sem ranking de apps |
| Pressão térmica do kernel | `Domain/ThermalPressure.swift` | Limitação térmica | Sem o aviso de limitação |
| UserNotifications | `Services/AlertNotifier.swift` | Alertas | Sem alertas |
| WidgetKit e App Group `F22LFNZSAZ.br.com.gbrlrg.termobar` | `Services/WidgetPublisher.swift`, `Shared/WidgetSnapshot.swift` | O widget lê o resumo gravado pelo app | Widget vazio (o App Group exige a assinatura do time) |
| ServiceManagement | `Services/LaunchAtLogin.swift` | Abrir ao iniciar a sessão | Sem abrir sozinho |
| App Intents | `Intents/` | Ações no app Atalhos e na Siri | Sem atalhos |
| Notarização da Apple | `scripts/release.sh` | Distribuição fora da App Store | O Gatekeeper bloqueia o app |

## Regras

- **Nada sai do Mac** além da busca por atualizações. O histórico fica em SQLite local.
- **APIs privadas do IOKit** (SMC e IOReport) impedem o App Sandbox; o app roda com o runtime endurecido.
- **Chave privada do Sparkle** só no Keychain de quem publica ([DEVELOPMENT.md](DEVELOPMENT.md#atualizações-sparkle)).
