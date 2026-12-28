# Stonks Duel - AI Agent Guidelines & Architecture Rules

This document governs the coding standards, architectural rules, and mandatory workflow directives for any AI coding agent working on **Stonks Duel**.

---

## 1. Mandatory Pre-Implementation Requirement

Before writing code, modifying schemas, or creating scenes, agents **MUST** read and adhere to the project specifications:
- [implementation_plan.md](file:///Users/ken/Documents/Freelance/stonks-duel/implementation_plan.md) — Backend REST API, PostgreSQL Schema, Laravel Reverb WebSockets, and Volatility Budget Validation.
- [docs/GAME_DESIGN_DOCUMENT.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/GAME_DESIGN_DOCUMENT.md) — Game Design Document (GDD), core loops, win conditions, and progression.
- [docs/ART_BIBLE_AND_STYLE_GUIDE.md](file:///Users/ken/Documents/Freelance/stonks-duel/docs/ART_BIBLE_AND_STYLE_GUIDE.md) — Art Bible, 16-bit pixel scaling, color palette hierarchy, and arena stage art.

---

## 2. Backend Software Engineering Best Practices (Laravel 12 / PHP 8)

1. **4-Layer Architecture**:
   - **Presentation**: Light Controllers (`MatchController.php`) and Eloquent API Resources (`MatchResource.php`).
   - **Validation**: Form Requests (`SubmitDrawnChartsRequest.php`, `ExecuteTradeRequest.php`).
   - **Domain / Service**: Single-purpose Actions (`ExecuteTradeAction.php`) and Stateless Services (`MatchService.php`, `IndicatorFactory.php`).
   - **Data Layer**: Eloquent Models (`Match`, `MatchPlayer`, `Instrument`, `Position`, `Transaction`, `TrajectoryTemplate`, `Indicator`).

2. **SOLID Principles**:
   - **Single Responsibility**: Every action class does exactly one task.
   - **Open/Closed**: Use Strategy pattern (`IndicatorStrategyInterface`) so new technical indicators can be added without modifying existing strategies.

3. **Strict Native PHP 8 Typing**:
   - Always declare strict parameter types and return types (`public function show(Match $match): MatchResource`).

4. **Automated API Docs via Dedoc Scramble**:
   - Use `dedoc/scramble` for OpenAPI documentation at `/docs/api`. Do **NOT** write verbose `@OA\` Swagger PHPDoc annotations.

5. **Minimal & Essential Source Code Comments**:
   - Write code comments **ONLY when strictly necessary** to explain non-obvious math (e.g. Coefficient of Variation $\text{CV} = \sigma / \mu$ budget validation, Sharpe Ratio equations).
   - Avoid redundant comments that simply restate self-descriptive native PHP 8 code.

---

## 3. Game Engineering & Godot 4 Best Practices

1. **Node Composition & Scene Decoupling**:
   - Favor node composition over deep inheritance trees.
   - Nodes communicate **UP via signals** (`signal match_turn_ready(player_id)`) and **DOWN via method calls** (`node.update_telemetry()`). Never reference parent nodes by hardcoded relative paths.

2. **Autoload Singleton Discipline**:
   - Limit Autoload singletons strictly to global engine managers: `NetworkManager.gd`, `ReverbClient.gd`, `GameStateManager.gd`, `ChiptuneAudioManager.gd`, and `MatchmakingManager.gd`.

3. **Responsive UI & Layout Anchors**:
   - Use Godot `Control` node anchors and responsive containers (`VBoxContainer`, `HBoxContainer`, `GridContainer`, `MarginContainer`) to support Web, Desktop, and Mobile resolutions dynamically.

4. **Centralized UI Theme Resource (`stonks_duel_pixel_theme.tres`)**:
   - Store all colors, font resources, and panel styles in the centralized theme resource. Do not inline ad-hoc color overrides on individual UI nodes.

5. **Performance & Visual Stability**:
   - Use monospace fonts (*JetBrains Mono*) for financial numbers to prevent UI text jitter.
   - Override `_draw()` on `ChartRenderer2D.tscn` for high-frequency chart rendering.

---

## 4. Verification & Walkthrough Requirements

- **Backend Tests**: Run PHPUnit (`./vendor/bin/phpunit`) to verify unit/feature coverage before declaring tasks complete.
- **Client Tests**: Run GUT (Godot Unit Testing) to verify GDScript math and parser logic.
- **Walkthrough Artifact**: Generate or update the `walkthrough.md` artifact after completing implementation phases to summarize code additions and verification results.
