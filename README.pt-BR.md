<p align="center">
  <img src="docs/imagens/icone.png" width="128" alt="Ícone do TermoBar">
</p>

<h1 align="center">TermoBar</h1>

<p align="center">
  <b>Descubra qual app está esquentando seu Mac — em watts, com histórico.</b>
</p>

<p align="center">
  <a href="https://github.com/gbrlrg/termo-bar/releases/latest"><img src="https://img.shields.io/github/v/release/gbrlrg/termo-bar?label=baixar&color=7b3ff2" alt="Baixar a última versão"></a>
  <img src="https://img.shields.io/badge/macOS-15%2B-black?logo=apple" alt="macOS 15 ou superior">
  <img src="https://img.shields.io/badge/Apple%20Silicon-only-black" alt="Só Apple Silicon">
  <a href="https://github.com/gbrlrg/termo-bar/actions/workflows/ci.yml"><img src="https://github.com/gbrlrg/termo-bar/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licen%C3%A7a-PolyForm%20Noncommercial-blue" alt="Licença PolyForm Noncommercial"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Português</b>
</p>

TermoBar é um app nativo de barra de menus para Macs com Apple Silicon. Ele mostra a temperatura do chip na barra e, ao clicar, cruza essa temperatura com a energia que cada app está gastando: dá para ver o pico no gráfico e, logo abaixo, qual app causou.

Diferente do "Impacto de Energia" do Monitor de Atividade, que é uma nota relativa, o TermoBar mostra **watts de verdade**, lidos dos contadores de energia do kernel, com CPU e GPU separadas e o histórico de até 90 dias.

<p align="center">
  <img src="docs/imagens/barra.png" width="200" alt="Temperatura na barra de menus">
</p>

<p align="center">
  <img src="docs/imagens/popover-claro.png" width="360" alt="Popover no tema claro">
  &nbsp;&nbsp;
  <img src="docs/imagens/popover-escuro.png" width="360" alt="Popover no tema escuro">
</p>

> [!NOTE]
> O software é fornecido no estado em que se encontra, sem garantias; veja a [licença](LICENSE). Encontrou um problema? [Abra uma issue](https://github.com/gbrlrg/termo-bar/issues).

## Instalar

1. Baixe o `TermoBar-<versão>.dmg` da [última versão](https://github.com/gbrlrg/termo-bar/releases/latest) e abra.
2. Arraste o **TermoBar** para **Aplicativos** e abra o app por lá. A temperatura aparece na barra de menus.

Requer um Mac com Apple Silicon e macOS 15 ou superior. O app e o DMG são assinados com Developer ID e notarizados pela Apple, então abrem sem alertas do Gatekeeper.

A partir da versão 1.3.0, o TermoBar se atualiza sozinho: busca versões novas no GitHub (você escolhe se ele faz isso automaticamente) e só instala uma atualização com a assinatura conferida. Para atualizar da 1.2.0 ou anterior, baixe a versão nova e substitua o app em Aplicativos. O histórico e os ajustes são mantidos.

## O que ele mostra

- **Temperatura do chip na barra**, em °C ou °F, com ou sem casa decimal, sozinha ou com os watts ou a velocidade do ventilador, e se quiser com um ícone ao lado de cada valor (termômetro, raio, ventilador).
- **Estado térmico do macOS** — de *Normal* a *Limitando desempenho* — direto da pressão térmica do kernel.
- **Gráfico de temperatura** com a linha colorida pela própria temperatura e os trechos de limitação térmica destacados.
- **Ventilador**: rotação em rpm, se está parado ou girando e um gráfico de quando girou, no mesmo eixo de tempo. Em Macs com ventilador, como o MacBook Pro e o Mac mini; o MacBook Air não tem.
- **Energia por app** em barras empilhadas, no mesmo eixo de tempo da temperatura.
- **Ranking "Apps que mais aquecem"**: watts médios, fatia da energia, se a GPU pesa, e uma linha do tempo de quando cada app esteve aberto e consumindo.
- **Processos de cada app agora**: clicando num app, a lista mostra os processos dele que estão consumindo, com nome legível, projeto e há quanto tempo rodam (ex.: *wrangler · dev · meu-site*, *Testes Swift*, um app no Simulador). Dali também dá para encerrar o app.
- **Badges clicáveis**: estado térmico, ventoinha e bateria abrem um card de detalhes (fração do período com limitação, pico do ventilador, capacidade máxima e ciclos).
- **Bateria** nos notebooks: carga, temperatura, se está carregando e o tempo que falta para acabar ou para carregar. A autonomia é uma estimativa com base nos últimos minutos de uso e só aparece depois de alguns minutos de medição.
- **Modo Pouca Energia**: indica quando está ligado e sugere ligar quando o Mac está sob pressão térmica, com atalho para os Ajustes da Bateria.
- **Períodos** de 15 min, 1 h, 24 h e 7 dias.
- **Alertas** de temperatura alta, limitação de desempenho e app gastando demais.
- **Exportação CSV** com CPU e GPU por app e a rotação do ventilador, leitura a leitura.
- **Widget** para a mesa e a Central de Notificações, com a temperatura e os apps que mais aquecem.
- **Atalhos e Siri**: ações "Obter a temperatura do Mac" e "Obter o app que mais aquece".
- **Em português e inglês**, conforme o idioma do Mac.

Passar o mouse sobre os gráficos mostra os valores do instante; passar o mouse num app destaca a cor dele no gráfico de energia, e clicar nele também abre os processos.

## Como cada número é medido

Precisão é o ponto central do TermoBar. Nenhuma das medições abaixo exige senha de administrador.

```mermaid
flowchart LR
    subgraph Kernel e hardware
        HID["Sensores HID<br/>PMU tdie1…14"]
        RU["proc_pid_rusage<br/>ri_energy_nj"]
        IOR["IOReport<br/>GPU Energy"]
        AGX["IORegistry<br/>AGXDeviceUserClient<br/>accumulatedGPUTime"]
        RESP["responsibility_get_pid_<br/>responsible_for_pid"]
        TP["notify<br/>thermalpressurelevel"]
        SMC["AppleSMC<br/>F0Ac"]
    end
    HID -->|"1 Hz, filtro de mediana"| T["Temperatura<br/>média e ponto mais quente"]
    RU -->|"nJ por processo"| CPU["W de CPU por processo"]
    IOR -->|"energia total"| GPU["W de GPU por processo"]
    AGX -->|"rateio por tempo de GPU"| GPU
    CPU --> APP["W por app"]
    GPU --> APP
    RESP -->|"agrupa helpers no app"| APP
    TP --> TH["Limitação térmica"]
    T --> DB[("SQLite<br/>24 h fino + resumo por minuto")]
    APP --> DB
    TH --> DB
    SMC -->|"1 Hz"| FAN["rpm do ventilador"]
    FAN --> DB
```

| Dado | De onde vem | Como é tratado |
|---|---|---|
| **Temperatura do chip** | Sensores do die do SoC (`PMU tdie*`) via `IOHIDEventSystemClient` | Lidos a cada segundo. Leituras fora de 10–130 °C ou que destoam mais de 25 °C da mediana são descartadas. Cada registro guarda a média das leituras do intervalo (tira ruído) e, à parte, o sensor mais quente (não esconde picos). |
| **CPU por app** | Contador de energia que o kernel mantém para cada processo (`proc_pid_rusage`, `ri_energy_nj`) | São nanojoules físicos — não o "Impacto de Energia" relativo do Monitor de Atividade. A diferença entre duas leituras dividida pelo tempo dá watts. |
| **GPU por app** | Energia total da GPU (`IOReport`, canal *GPU Energy*) + tempo de GPU de cada processo (`AGXDeviceUserClient` → `accumulatedGPUTime`) | A energia é dividida na proporção do tempo de GPU. O WindowServer recebe correção (veja abaixo). |
| **Agrupamento por app** | `responsibility_get_pid_responsible_for_pid` | Cada processo conta para o app responsável por ele, como no Monitor de Atividade: helpers do navegador vão para o navegador, compiladores lançados no terminal vão para o terminal. |
| **Ventilador** | Controlador do sistema (SMC, chaves `F0Ac`, `F0Mn`, `F0Mx`) via `AppleSMC` | Lida a cada segundo, sem root. Cada registro guarda a média dos ventiladores no intervalo. Abaixo de 100 rpm conta como parado. |
| **Limitação térmica** | Notificação `com.apple.system.thermalpressurelevel` | Cinco níveis (nominal, moderada, pesada, crítica, suspensão). A partir de *pesada* o macOS reduz a frequência do chip. |
| **Apps abertos e em uso** | `NSWorkspace` | Apps com janela/ícone no Dock e o app em primeiro plano em cada registro. |

### A correção do WindowServer

O tempo de GPU que o macOS registra inclui o tempo em que o trabalho espera na fila. Quando outro processo ocupa a GPU, o tempo do WindowServer (que desenha a tela) quase triplica sem que ele gaste mais energia — e um rateio ingênuo daria a ele quase metade do consumo de quem realmente está usando a GPU.

O TermoBar aprende quanto a GPU gasta quando só o WindowServer a usa e, quando há disputa, limita a parte dele a 1,5× esse valor. O restante vai para os processos que disputam a GPU, na proporção do tempo de cada um.

### Validação

Medições feitas num MacBook com Apple M5 e macOS 27:

| Teste | Resultado |
|---|---|
| Um núcleo de desempenho a 100% (`yes > /dev/null`) | **6,6 W** de CPU atribuídos ao processo |
| Laço de cálculo em Metal saturando a GPU (~17 W) | Rateio ingênuo: 1,6–2,8 W para a carga e 8–13 W para o WindowServer. **Com a correção: 13–16 W para a carga e 1,5 W para o WindowServer** |
| Atraso do contador de energia da GPU | Nenhum: sobe e desce no mesmo meio segundo da carga |
| Consumo do próprio TermoBar | **0,6%** de um núcleo em média, abaixo de 5 mW; cerca de 1,5% enquanto o popover está aberto |

### Limites conhecidos

- A **CPU** de processos que rodam como outro usuário (kernel, WindowServer, daemons de root) não é legível sem privilégio e fica de fora. A **GPU** desses processos entra na conta.
- No macOS 27, o IOReport sem root só entrega a energia da **GPU**; CPU e Neural Engine vêm zerados. Por isso a CPU vem do contador por processo.
- A GPU por app é um rateio corrigido, não uma leitura direta: o macOS não expõe energia de GPU por processo.

## Ajustes

<p align="center">
  <img src="docs/imagens/ajustes-sensores.png" width="420" alt="Ajustes: sensores ao vivo">
  &nbsp;
  <img src="docs/imagens/ajustes-precisao.png" width="420" alt="Ajustes: como medimos">
</p>
<p align="center">
  <img src="docs/imagens/ajustes-alertas.png" width="420" alt="Ajustes: alertas">
  &nbsp;
  <img src="docs/imagens/ajustes-barra.png" width="420" alt="Ajustes: barra de menus">
</p>

| Aba | Opções |
|---|---|
| **Geral** | Abrir no início da sessão, busca automática de atualizações, temperatura exibida (média do chip ou ponto mais quente), unidade (°C/°F), casas decimais, intervalo de registro (2/5/10 s) |
| **Barra de menus** | Somente ícone, somente temperatura, temperatura e watts ou temperatura e velocidade do ventilador, com ícones ao lado dos valores se quiser; mostrar só o ícone enquanto estiver frio |
| **Alertas** | Temperatura acima de um limite por 30 s; limitação de desempenho; app acima de X W em média por N minutos (na bateria, o aviso diz quanto da carga ele tira por hora) |
| **Sensores** | Leitura ao vivo de cada ventilador, com mínimo e máximo; de cada sensor do chip, com nome legível e se entra na média; e dos outros sensores (placa, bateria, luz ambiente) |
| **Dados** | Retenção (7/30/90 dias), exportar CSV, mostrar no Finder, apagar histórico |
| **Precisão** | A metodologia acima, dentro do app |
| **Sobre** | Versão, link para as versões no GitHub, um botão que copia as informações do sistema para pedidos de suporte e as licenças de terceiros |

## Histórico e privacidade

Tudo fica só neste Mac, em `~/Library/Application Support/TermoBar/history.sqlite`:

- **Leituras finas** (um registro a cada 2–10 s) por 24 horas.
- **Resumo por minuto** pelo período escolhido (7, 30 ou 90 dias).

O widget lê um resumo pequeno (temperatura atual e os três apps que mais gastam) que o app grava em `~/Library/Group Containers/F22LFNZSAZ.br.com.gbrlrg.termobar`.

Nenhum dado sai do computador. Não há telemetria nem conta. A única conexão é a busca por atualizações, que lê a lista de versões no GitHub.

## Segurança

- **Assinado e notarizado**: o app e o DMG têm assinatura Developer ID e o carimbo de notarização da Apple, e o app roda com o runtime endurecido do macOS, que bloqueia injeção de código e bibliotecas não assinadas.
- **Atualizações conferidas**: o Sparkle só instala uma atualização cuja assinatura EdDSA confere com a chave pública embutida no app, baixada por HTTPS do GitHub.
- **Mínimo privilégio**: sem senha de administrador, sem auxiliar, sem extensão de kernel. O widget roda no App Sandbox e só lê o resumo que o app grava para ele.
- **Dados locais protegidos**: a pasta do histórico só é legível pelo seu usuário; todo valor entra no SQLite por parâmetro, nunca interpolado no SQL; *Apagar histórico* compacta o arquivo para os registros apagados não ficarem no disco.
- **CSV seguro**: nomes de processo que começam com `=`, `+`, `-` ou `@` são neutralizados para não virarem fórmulas ao abrir a exportação numa planilha.
- **Revisado com base no [OWASP Top 10 (2025)](https://top10.owasp.org/2025/)**, nas categorias que se aplicam a um app local (cadeia de suprimentos, integridade, injeção, configuração).

Encontrou uma vulnerabilidade? Reporte de forma privada pelos [avisos de segurança do GitHub](https://github.com/gbrlrg/termo-bar/security/advisories/new), em vez de abrir uma issue pública.

## Perguntas frequentes

**Por que não está na Mac App Store?**
Para medir a energia de cada app, o TermoBar lê contadores de outros processos e usa APIs privadas do macOS. A App Store exige o App Sandbox, que bloqueia as duas coisas.

**Precisa de senha de administrador ou de um helper instalado?**
Não. Tudo é lido como usuário comum; nada é instalado fora do próprio app.

**Quanto ele gasta de bateria?**
Em média 0,6% de um núcleo, abaixo de 5 mW. Enquanto o popover está aberto, cerca de 1,5%.

**Por que a temperatura é diferente da de outro app?**
Cada app escolhe sensores diferentes. O TermoBar mostra por padrão a média dos sensores do die do chip, que é a mais estável; em Ajustes › Geral dá para trocar pelo ponto mais quente, que reage mais rápido a picos. A aba Sensores mostra cada leitura.

**O ventilador aparece em todos os Macs?**
Só nos que têm ventilador, como o MacBook Pro e o Mac mini. No MacBook Air, que não tem, o TermoBar esconde essa parte. O MacBook Pro desliga o ventilador quando o chip está frio, e ele aparece como parado; no Mac mini ele costuma girar sempre, na rotação mínima.

**Como adiciono o widget?**
Clique com o botão direito na mesa › Editar Widgets…, procure TermoBar e escolha o tamanho pequeno ou médio. O widget se atualiza quando a temperatura ou o app do topo mudam; o macOS limita quantas vezes os widgets são redesenhados, então ele não acompanha segundo a segundo como a barra.

**Como uso com Atalhos e Siri?**
As ações "Obter a temperatura do Mac" e "Obter o app que mais aquece" aparecem no app Atalhos, em TermoBar, sem configurar nada. Também dá para pedir à Siri, por exemplo "Temperatura do Mac no TermoBar".

**Como funcionam as atualizações?**
O TermoBar usa o [Sparkle](https://sparkle-project.org), o padrão de atualização dos apps de Mac fora da App Store. Ele lê a lista de versões no GitHub e só instala uma atualização cuja assinatura EdDSA confere com a chave embutida no app e que é assinada pelo mesmo desenvolvedor na Apple. Quando a busca automática encontra uma versão nova, aparece um botão "Atualizar" no rodapé do popover. Também dá para buscar à mão no menu Ajustes do popover › Buscar Atualizações…

**Funciona em Mac com Intel?**
Não. Os sensores e contadores usados só existem no Apple Silicon.

**Por que alguns processos do sistema não aparecem com CPU?**
O macOS não deixa um app comum ler a energia de CPU de processos de outros usuários, como o kernel e o WindowServer. A GPU deles entra na conta. Veja [Limites conhecidos](#limites-conhecidos).

## Desinstalar

1. Se ele abre no início da sessão, desligue isso antes (Ajustes › Abrir no início da sessão).
2. Encerre o TermoBar: clique na temperatura na barra, depois em Ajustes › Encerrar TermoBar.
3. Apague o `TermoBar.app` de Aplicativos.
4. Para apagar também o histórico e os ajustes:

```sh
rm -rf ~/Library/Application\ Support/TermoBar
rm -rf ~/Library/Group\ Containers/F22LFNZSAZ.br.com.gbrlrg.termobar
rm -rf ~/Library/Caches/br.com.gbrlrg.termobar
defaults delete br.com.gbrlrg.termobar
```

## Compilar a partir do código

Requer Mac com Apple Silicon, Xcode 16 ou superior e [XcodeGen](https://github.com/yonaskolb/XcodeGen). O projeto Xcode é gerado a partir do `project.yml`.

```sh
brew install xcodegen
xcodegen generate
xcodebuild test -project TermoBar.xcodeproj -scheme TermoBar -destination 'platform=macOS,arch=arm64'
xcodebuild -project TermoBar.xcodeproj -scheme TermoBar -configuration Release -derivedDataPath build build
open build/Build/Products/Release/TermoBar.app
```

A lógica pura (agregação, ranking, alertas, rateio da GPU, filtro dos sensores, decodificação do SMC, histórico SQLite, CSV, preferências e todos os textos das telas) fica em tipos sem AppKit nem SwiftUI e é coberta por mais de 200 testes unitários (Swift Testing). O CI roda o `swift-format` e os testes em cada pull request.

Veja [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) para distribuição, idiomas, arquitetura e ferramentas de diagnóstico.

Arquitetura, integrações e bibliotecas: [docs/arquitetura.md](docs/arquitetura.md), [docs/integracoes.md](docs/integracoes.md) e [docs/bibliotecas.md](docs/bibliotecas.md).

## Licença

O código está disponível sob a [PolyForm Noncommercial 1.0.0](LICENSE): você pode usar, estudar, modificar e redistribuir o TermoBar para fins **não comerciais** (uso pessoal, estudo, pesquisa, organizações sem fins lucrativos e instituições públicas). Uso comercial não é permitido sem autorização por escrito.

Por ter essa restrição, o TermoBar é *source-available*, não open source na definição da OSI.

O TermoBar inclui o [Sparkle](https://github.com/sparkle-project/Sparkle) (licença MIT) para as atualizações. A licença dele acompanha o app, em Ajustes › Sobre › Licenças de terceiros.

Copyright © 2026 Gabriel Rigon.
