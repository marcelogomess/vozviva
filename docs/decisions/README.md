# Architecture Decision Records

Format: Context · Problem · Alternatives considered · Decision · Consequences. Status is one of **Proposed**, **Accepted**, **Superseded by NNNN**.

Write an ADR when a change adds/replaces a dependency, changes a `core/*/domain` contract, changes the lifetime of shared infrastructure providers, changes what is persisted, or changes audio event semantics. Not for local refactors.

| # | Title | Status |
|---|---|---|
| [0001](0001-clean-architecture-feature-first.md) | Clean Architecture + Feature-First with Riverpod as DI | Accepted (records existing decision) |
| [0002](0002-audio-pipeline-lifecycle.md) | Audio pipeline provider lifetime and mic ownership | Accepted |
| [0003](0003-vocalization-duration-semantics.md) | Vocalization duration semantics (continuous sound, no upper cut-off, voiced-time noise filter) | Accepted |
| [0004](0004-persistence-models-separate-from-domain.md) | Keep Hive models out of the domain layer | **Proposed — needs approval** |
