---
name: vozviva-ui-ux
description: Child-friendly, accessible UI/UX rules for VozViva (AppTheme/AppColors tokens, measured contrast, touch targets, responsive layout, feedback copy in pt-BR, animation and motion, Semantics, low cognitive load). Use when creating or changing screens, widgets in lib/shared or features/*/presentation, colors, typography, feedback messages, or animations.
---

# UI/UX for VozViva

Audience: non-verbal or minimally verbal children (often with motor, sensory or cognitive differences) playing with a caregiver nearby. Optimize for **predictability, low cognitive load, and immediate positive feedback**.

## Design tokens (`lib/shared/themes/`)

- `AppColors`: primary `#6B9BD2`, secondary `#F4A261`, success `#2A9D8F`, error `#E76F51` (soft), background `#F8F9FA`, text `#212529`/`#6C757D`.
- `AppTheme.lightTheme`: Material 3, large text (display 24–32, headline 20), icons 32, buttons with 12–16 radius. Only a light theme exists.
- Use tokens; never inline hex in features.

## Measured contrast (WCAG 2.x) — fix before adding more uses

| Pair | Ratio | Status |
|---|---|---|
| White on primary (all `GameButton`s, AppBar) | 2.90 | **Fails** AA, even large text (3.0) |
| Success `#2A9D8F` on `#DEE2E6` (visualizer % text) | 2.55 | **Fails** |
| White on secondary | 2.06 | Fails — do not use |
| textSecondary on background | 4.45 | Fails AA normal text by a hair; OK for ≥18.66 px bold |
| White on primaryDark `#4A7BA7` | 4.48 | Passes large text |
| textPrimary on primary | 5.32 | Passes |

Changing brand colors is a product decision (roadmap F-4); until then prefer `primaryDark` for filled buttons in new UI.

## Interaction rules

- Touch targets ≥ 48×48 dp; primary actions use `GameButton` (200×80). One primary action per screen.
- No time pressure, no score-loss, no failure states for the child. Points/levels are optional, never punitive.
- Feedback within ~200 ms of a vocalization (visual first; sound/haptics need a decision on hearing sensitivity).
- Errors: neutral caregiver-oriented SnackBar in pt-BR ("Não foi possível usar o microfone agora. Tente novamente."). Never "Erro", stack traces, or English.
- Permission rationale explains *no sound is recorded*; offer "Ajustes" when permanently denied.

## Layout

- Must not overflow at 360×640 portrait, 800×600, and with text scale 1.5. Use `LayoutBuilder` to size visualizers (pattern: `volume_game_widget.dart`, `min(250, maxHeight*0.4)`), and `SingleChildScrollView` as a safety net.
- Keep the main action within thumb reach; avoid content that moves under the finger.

## Motion & sensory

- Respect `MediaQuery.of(context).disableAnimations`.
- No flashing (> 3 Hz) and no sudden loud sounds. Visualizer motion should be smooth (consider `TweenAnimationBuilder` rather than raw jumps at 10–50 Hz).

## Semantics

- Icons that convey state need `Semantics(label: ...)` (e.g., mic on/off in `AudioVisualizer` — currently missing).
- Percentages are meaningless to the child; prefer visual magnitude. The visualizer currently shows `NN%` (review with product).

## Pending product decisions affecting UI

- D-1 volume calibration (visualizer barely moves for normal speech).
- D-2 copy "Fale mais alto para ganhar pontos!" and prominent "Pontuação" — performance pressure vs. principles 1/10.

## Checklist

- [ ] Tokens only; contrast of new pairs ≥ 4.5 (or ≥ 3 for ≥ 24 px / 18.66 px bold).
- [ ] Targets ≥ 48 dp; one primary action.
- [ ] Overflow-free at the three sizes above (widget test).
- [ ] Copy pt-BR, positive, no technical errors.
- [ ] Semantics labels for state icons; animations respect reduced motion.
