# VozViva

Aplicativo educacional inclusivo em Flutter para crianças não verbais ou minimamente verbais, com foco em estimular o uso espontâneo da voz por meio de jogos.

## Características

- ✅ Processamento de áudio 100% on-device
- ✅ Funciona offline
- ✅ Sem gravação ou envio de áudio
- ✅ UX sem frustração: toda vocalização é válida
- ✅ Arquitetura modular e escalável
- ✅ Privacidade by design (conformidade LGPD/COPPA é um objetivo — ainda não validada; ver `docs/PROJECT_AUDIT.md`)

## Arquitetura

O projeto segue Clean Architecture com organização Feature-First:

- `core/`: Funcionalidades transversais (áudio, jogos, progresso)
- `features/`: Jogos individuais
- `shared/`: Componentes compartilhados

## Tecnologias

- Flutter 3.x
- Riverpod 2.x (State Management)
- Hive (Persistência local)
- Record (Captura de áudio)
- Autocorrelação (Detecção de pitch - implementação própria)

## Desenvolvimento

```bash
# Instalar dependências
flutter pub get

# Gerar código (Riverpod, Hive)
dart run build_runner build --delete-conflicting-outputs

# Executar testes
flutter test

# Executar app
flutter run

# Gate de qualidade completo (pub get, codegen, analyze, test)
./tool/check.sh
```

## Documentação

- [ARCHITECTURE.md](ARCHITECTURE.md) — arquitetura e status de implementação
- [docs/PROJECT_AUDIT.md](docs/PROJECT_AUDIT.md) — auditoria do projeto
- [docs/ARCHITECTURE_REVIEW.md](docs/ARCHITECTURE_REVIEW.md) — revisão de arquitetura e decisões pendentes
- [docs/ROADMAP.md](docs/ROADMAP.md) — roadmap
- [docs/DEVELOPMENT_GUIDELINES.md](docs/DEVELOPMENT_GUIDELINES.md) — padrões e Definition of Done
- [docs/decisions/](docs/decisions/) — ADRs
- [docs/CLAUDE_SKILLS.md](docs/CLAUDE_SKILLS.md) — Skills do Claude Code

