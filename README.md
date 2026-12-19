# Human Being Audio — Studio SDK (`studio-sdk`)

Lightweight (~5.5 MB) shared C++20 DSP, UI kit, plugin-host, and CMake build SDK extracted from [human-being-audio](https://github.com/human-being-audio/human-being-audio) for standalone Human Being Audio plugin repositories.

## Contents

- `modules/dsp` (`hba_dsp`) — Real-time, allocation-free, `[[clang::nonblocking]]` DSP primitives (filters, HIIR oversampling, ADAA, granular/spectral/additive sample engines, modulation math, microtuning).
- `modules/core` (`hba_core`, `hba_core_testing`) — Preset serialization, Undo/Redo history, modulation matrix, MIDI learn, WAV/SMF I/O, Mutate, and parameter reference tests.
- `modules/visage-ui` (`hba_visage_ui`, `hba_studio_kit`) — Shared Visage GPU UI kit, embedded Inter fonts, controls, graphs, preset library, Motion editor, and scripted snapshot harness.
- `modules/plugin-host` (`hba_plugin_host`, `hba_plugin_host_testing`) — JUCE 9 + CLAP + AAX bridges, lock-free state/telemetry mailboxes, MTS-ESP microtuning, About page, and shared host test suites.
- `cmake/` — Pinned CPM dependencies (`JUCE 9.0.7`, `Visage`, `clap-juce-extensions`, `Catch2`, `pocketfft`), `StandaloneProduct.cmake`, `FetchModel.cmake` (SHA-256 verified Hugging Face weight fetching), and `standalone-presets.json`.

## Adding `studio-sdk` to a Standalone Plugin Repo

```sh
git submodule add https://github.com/human-being-audio/studio-sdk.git studio
```

Then in your plugin repo:
1. Add `product.json` with your `slug`, `name`, `bundle`, `manufacturerCode`, `pluginCode`, and `license`.
2. Add a 6-line `CMakePresets.json`:
   ```json
   {
     "version": 6,
     "include": ["studio/cmake/standalone-presets.json"]
   }
   ```
3. In `CMakeLists.txt`:
   ```cmake
   set(HBA_STUDIO_ROOT "${PROJECT_SOURCE_DIR}/studio")
   include("${HBA_STUDIO_ROOT}/cmake/StudioProject.cmake")
   include("${HBA_STUDIO_ROOT}/cmake/FetchModel.cmake") # if using HF weights
   hba_product_setup(NS)
   ```
4. In `plugin/CMakeLists.txt`:
   ```cmake
   include("${HBA_STUDIO_ROOT}/cmake/StandaloneProduct.cmake")
   hba_standalone_product()
   ```

## Syncing Updates from the Monorepo

```sh
./scripts/sync-from-monorepo.sh /path/to/human-being-audio
```

## Licensing & Templates

- `studio-sdk` is dual-licensed by Human Being Audio: open-source under `GPL-3.0-or-later` (see [LICENSE](LICENSE)), and licensed directly by Human Being Audio for its own commercial and source-available standalone plugins (paired with JUCE Starter/Indie/Pro).
- Standard standalone repo layout (for all 2027+ standalone HBA plugins):
  - `product.json` — canonical slug, bundle ID, plugin code, license, and stage (`development` until release)
  - `AGENTS.md` — concise repo invariants, build/test commands, and context pointers (from `templates/AGENTS-standalone.md`)
  - `docs/research/<plan>.md` — agent-executable research plans with frozen baselines and quantitative completion gates
  - `LICENSE` + `LICENSE-MODEL.md` — code license separated cleanly from Hugging Face model weights license
- Reusable templates live in `templates/`:
  - `templates/AGENTS-standalone.md` — Standard `AGENTS.md` for standalone HBA plugin repos.
  - `templates/LICENSE-PolyForm-Noncommercial-1.0.0.md` — Source-available / non-commercial plugin code (free to compile, inspect, and learn from personally; commercial use and cloning reserved for Human Being Audio).
  - `templates/LICENSE-MODEL-Noncommercial.md` — Non-Commercial + No-Distillation neural model weights license for Hugging Face repositories.
