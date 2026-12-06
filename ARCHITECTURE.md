# Arquitetura VozViva

## Visão Geral

Aplicativo Flutter educacional inclusivo para crianças não verbais ou minimamente verbais, seguindo Clean Architecture com organização Feature-First.

## Estrutura do Projeto

```
lib/
├── core/                    # Funcionalidades transversais
│   ├── audio/              # Core de processamento de áudio
│   ├── games/              # Engine de jogos
│   ├── progress/           # Sistema de progressão
│   ├── permissions/         # Gerenciamento de permissões
│   ├── di/                 # Dependency Injection
│   ├── error/              # Tratamento de erros
│   └── utils/              # Utilitários
├── features/               # Features do app (jogos)
│   ├── game_template/      # Template base para novos jogos
│   └── game_1/             # Jogo de volume (exemplo)
└── shared/                 # Componentes compartilhados
    ├── widgets/            # Widgets reutilizáveis
    └── themes/             # Temas e estilos
```

## Camadas da Arquitetura

### 1. Domain Layer (Regras de Negócio)
- **Entities**: Entidades de domínio puras
- **Use Cases**: Lógica de negócio
- **Repository Interfaces**: Contratos de repositórios

### 2. Data Layer (Acesso a Dados)
- **Data Sources**: Fontes de dados (Hive, Audio Stream)
- **Repository Implementations**: Implementação dos repositórios
- **Models**: Modelos de dados

### 3. Presentation Layer (UI)
- **Pages**: Páginas do app
- **Widgets**: Componentes de UI
- **Providers**: Riverpod providers para estado

## Componentes Principais

### Core de Áudio
- **DetectVolume**: Cálculo de RMS para detecção de volume
- **DetectDuration**: Detecção de duração de som
- **DetectPitch**: Análise de frequência (pitch)
- **AudioEventBus**: Sistema de eventos para comunicação

### Engine de Jogos
- **GameEngineRepository**: Orquestração de jogos
- **ProcessVocalInput**: Processamento de entrada vocal
- **AdaptDifficulty**: Adaptação de dificuldade
- **CalculateProgress**: Cálculo de progresso

### Sistema de Progressão
- **ProgressRepository**: Gerenciamento de progresso
- **AdaptiveSettings**: Configurações adaptativas
- **UserProgress**: Progresso do usuário
- **SessionStats**: Estatísticas de sessão

## Fluxo de Dados

```
Microfone → AudioStreamDataSource → AudioProcessorRepository 
→ AudioEvent → GameEngine → GameState → UI
```

> **Estado atual (2026-12-06):** o trecho `→ GameEngine → GameState` ainda não existe na prática —
> a `VolumeGamePage` consome `AudioEvent` via `AudioEventBus` e calcula a pontuação na própria página.
> Ver `docs/ARCHITECTURE_REVIEW.md` §4 (proposta C-2).

### Ciclo de vida do microfone (ADR 0002 — implementado)

- Providers de áudio são `@Riverpod(keepAlive: true)`; o microfone tem dono explícito.
- Quem chama `AudioEventBus.start()` chama `stop()` no `dispose` da página e quando o app vai para
  segundo plano (`AppLifecycleListener.onHide`). `start`/`stop` são idempotentes.
- Descartar o bus com captura ativa para o microfone (garantia de privacidade).
- Amostras PCM16 são decodificadas por `Pcm16Decoder` e nunca persistidas.

## Status de implementação

| Componente | Status |
|---|---|
| Core de áudio (volume, duração, event bus) | Funcional e testado |
| Detecção de pitch | Implementada; só detecta sinais muito altos; desabilitada por padrão |
| Engine de jogos (`GameEngineRepository` etc.) | Domínio existe; nenhum jogo usa |
| Sistema de progressão (Hive) | Não inicializado/não conectado (ADR 0004 proposta) |
| Permissões (use cases) | Não usados; página usa `permission_handler` diretamente |
| Template de jogo | Apenas UI, sem áudio |
| iOS | Projeto Xcode ausente — não compila |

Documentação complementar: `docs/PROJECT_AUDIT.md`, `docs/ARCHITECTURE_REVIEW.md`,
`docs/ROADMAP.md`, `docs/DEVELOPMENT_GUIDELINES.md`, `docs/decisions/`, `docs/CLAUDE_SKILLS.md`.

## Tecnologias

- **Flutter 3.x**: Framework
- **Riverpod 2.x**: State Management
- **Hive**: Persistência local
- **Record**: Captura de áudio
- **Autocorrelação**: Detecção de pitch (implementação própria)

## Testes

- **Unit Tests**: Use cases, detectores e repositórios (áudio testado sem microfone, com sinais sintéticos)
- **Widget Tests**: Componentes e páginas (com repositório falso e permissão simulada)
- **Privacy Tests**: `test/privacy/` — invariantes de privacidade
- **Integration Tests**: pasta `test/integration/` contém testes de domínio; ainda não há `integration_test/` em dispositivo

## Próximos Passos

1. Executar `flutter pub get`
2. Executar `dart run build_runner build --delete-conflicting-outputs` para gerar código
3. Configurar permissões no Android/iOS
4. Testar em dispositivo real
5. Adicionar mais jogos usando o template

