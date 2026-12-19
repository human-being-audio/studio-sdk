# <PRODUCT_NAME> — Agent Guide

Standalone Human Being Audio plugin repository (`<CODE_LICENSE>` code; neural weights, if any, governed separately by `LICENSE-MODEL.md`). Shared studio primitives (`cmake/`, `modules/{dsp,core,visage-ui,plugin-host}`) live in the `studio/` submodule (`human-being-audio/studio-sdk`) — update shared primitives upstream rather than forking them here.

## Non-Obvious Invariants

- **Weights never enter Git.** Fetch and SHA-256 verify neural weights at configure time via `studio/cmake/FetchModel.cmake` (Hugging Face + local cache).
- **Audio thread is `[[clang::nonblocking]]`.** Inside `engine/`, use explicit loops instead of `std::array::fill()` and nested binary `std::max` instead of `std::max({...})` initializer lists (MSVC/Clang function-effect analysis).
- **Parameter reference parity.** After changing parameter tables or help strings, regenerate `docs/parameters.json`:
  ```sh
  HBA_WRITE_PARAMETER_REFERENCE=1 ./build/dev/tests/<ns>_core_tests "*reference*"
  ```
- **Data & model licensing boundary.** Training datasets and code must remain commercially spotless (`CC0 1.0`, `CC BY 4.0`, or HBA-owned). Never train on, copy code from, or distill from non-commercial checkpoints or uncleared sample libraries.

## Build & Verification

```sh
CPM_SOURCE_CACHE="$HOME/.cache/CPM" cmake --preset dev
cmake --build --preset dev
ctest --preset dev --output-on-failure

# Visage debug assertions at 1x and 2x display scale
CPM_SOURCE_CACHE="$HOME/.cache/CPM" cmake --workflow --preset assertions
```

## Context Pointers

- **Research plans:** Place multi-phase R&D and model plans in `docs/research/<version>-plan.md` with hard quantitative completion gates, and link each active plan here with its trigger condition.
- **SDK sync:** Bump shared primitives with `git -C studio pull origin main` and re-run `ctest --preset dev`.
