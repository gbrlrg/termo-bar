# Arquitetura

Como o código do TermoBar está organizado. Para compilar e testar, veja [DEVELOPMENT.md](DEVELOPMENT.md); serviços externos em [integracoes.md](integracoes.md).

O código é dividido em camadas; as de cima dependem das de baixo, nunca o contrário.

| Pasta | Responsabilidade |
|---|---|
| `App/` | Ponto de entrada, raiz de composição (`AppDependencies`) e captura de tela de diagnóstico |
| `Intents/` | Ações do app Atalhos e frases da Siri (App Intents) |
| `Shared/` | Resumo gravado pelo app e lido pelo widget (`WidgetSnapshot`), compilado nos dois alvos |
| `UI/` | Telas SwiftUI: barra de menus, popover, Ajustes, componentes e tema. Recebem os serviços pelo `Environment` |
| `Presentation/` | O que as telas mostram, sem SwiftUI: valores da barra, textos dos badges, dos gráficos e das notificações, abas dos Ajustes |
| `Services/` | Estado do app e integração com o macOS: coleta (`Monitor`), preferências, notificações, item de login, widget, atualizações (Sparkle) e log |
| `Hardware/` | Leitura do hardware: sensores de temperatura (IOHID), ventoinhas (SMC), energia de CPU por processo, GPU (IOReport/IORegistry) e pressão térmica; `Bridging.h` declara as funções privadas e a estrutura do SMC |
| `Persistence/` | Histórico em SQLite (instruções preparadas, transações) e exportação CSV |
| `Domain/` | Modelo e regras puras, sem AppKit nem SwiftUI: amostras, resumo por minuto e por período, cores por app, política de alertas, unidades e formatação, e as contas dos leitores de hardware (rateio da GPU, filtro dos sensores, valores do SMC) |

| Arquivo | Responsabilidade |
|---|---|
| `Domain/Sample.swift` | Registro do histórico, resumo por minuto e cálculos sobre coleções de amostras |
| `Domain/RangeSummary.swift` | Agregação por período: ranking, barras empilhadas, linhas do tempo |
| `Domain/AlertPolicy.swift` | Quando avisar: temperatura sustentada, limitação térmica, app acima do limite, intervalo entre repetições |
| `Hardware/TemperatureSensors.swift` | Sensores do die e filtro de leituras implausíveis |
| `Hardware/FanReader.swift` | Rotação, mínimo e máximo de cada ventoinha, lidos do AppleSMC |
| `Domain/Battery.swift`, `Domain/BatteryRuntime.swift` | Estado da bateria lido do IORegistry (saúde, energia, potência de descarga) e a autonomia estimada pela média recente |
| `Hardware/BatteryReader.swift` | Propriedades do `AppleSmartBattery`, sem privilégio de administrador |
| `Hardware/EnergySampler.swift` | Energia de CPU por processo e agrupamento por app responsável |
| `Hardware/GPUSampler.swift` | Energia da GPU e tempo de GPU por processo; o rateio e a correção do WindowServer ficam em `Domain/GPUAttribution.swift` |
| `Services/Monitor.swift` | Coleta a cada segundo e mantém o estado da interface; fechar registros e virar o minuto ficam em `Domain/SampleAccumulator.swift` |
| `Persistence/HistoryStore.swift` | Leitura e escrita do histórico |

## Diagrama

```
            UI/ (SwiftUI)  ◀── Presentation/ (textos e valores)
                 ▲                        ▲
                 │ Environment            │
   App/ ──▶ Services/ (Monitor, alertas, widget, Sparkle) ──▶ Persistence/ (SQLite, CSV)
                 │                        │
                 ▼                        ▼
            Hardware/ (IOKit, SMC, IOReport, proc_*) ──▶ Domain/ (regras puras)

   TermoBarWidget/ ◀── App Group ◀── Shared/WidgetSnapshot
```

As setas apontam para quem é usado; `Domain/` não depende de ninguém.

## Fluxo de uma leitura

1. `Services/Monitor.swift` acorda a cada segundo e pede as leituras a `Hardware/` (temperatura, ventoinhas, energia de CPU e GPU por processo, bateria, pressão térmica).
2. `Domain/SampleAccumulator.swift` junta as leituras do intervalo num registro (`Sample`) e, na virada do minuto, num resumo.
3. `Persistence/HistoryStore.swift` grava no SQLite; `Services/WidgetPublisher.swift` publica o resumo no App Group para o widget.
4. `Presentation/` transforma o estado em textos e valores; `UI/` só desenha.
5. `Domain/AlertPolicy.swift` decide se avisa; `Services/AlertNotifier.swift` manda a notificação.
