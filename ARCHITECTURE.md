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

## Tecnologias

- **Flutter 3.x**: Framework
- **Riverpod 2.x**: State Management
- **Hive**: Persistência local
- **Record**: Captura de áudio
- **Autocorrelação**: Detecção de pitch (implementação própria)

## Testes

- **Unit Tests**: Use cases do Domain
- **Widget Tests**: Componentes de UI
- **Integration Tests**: Fluxo completo

## Próximos Passos

1. Executar `flutter pub get`
2. Executar `flutter pub run build_runner build` para gerar código
3. Configurar permissões no Android/iOS
4. Testar em dispositivo real
5. Adicionar mais jogos usando o template

