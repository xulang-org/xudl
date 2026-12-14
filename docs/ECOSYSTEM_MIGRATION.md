# Ecosystem Migration Guide (Plan B: `xu` Stdlib `#internal/platform` + `xudl`)

Under **Plan B**, the core window, surface, audio stream, and Metal/GPU driver lives natively inside **`xu` stdlib (`#internal/platform`)**, so `#window`, `#gpu`, `#gpu/layout`, `#gpu/video`, and `#audio/stream` run with **zero `libSDL3` dependency** automatically. **`xudl`** (`github.com/xulang-org/xudl`) remains the home for `input`, `sys`, `app`, `compat`, and cross-platform Vulkan/D3D12 driver incubation.

---

## 1. `xu` Standard Library (`#window`, `#gpu`, `#audio/stream`)

- **`#internal/platform`** (`xu/src/internal/platform/`): pure-Xu driver powering `#window` (incl. `desktop.xu`), `#gpu`, `#gpu/soft`, `#gpu/video`, and `#audio/stream` across macOS (`$macos`), Linux (`$linux`), Windows (`$windows`), and XuOS (`$xuos`).
- **`#internal/sdl`** remains untouched solely for iOS/Android `--phone-profile game` (`xu/src/cmd/phone/`).
- **Additive stdlib APIs**: `#window` adds `desktop.xu` (`open_borderless`, `set_title`, `set_min_size`/`set_max_size`, `set_bordered`/`set_resizable`, `maximize`/`raise`, `set_hit_test_margins`, `set_live_resize_callback`, `clipboard_text`/`set_clipboard_text`, `set_cursor`/`set_custom_cursor`/`set_cursor_visible`), and `#audio/stream` adds `open_dummy_playback` and `submit_pcm16_i64`.

---

## 2. `horizon` (`horizon/platform/desktop.xu`)

**Current state**: Imports `#window`, `#window/events`, `#audio/stream`, plus ~20 direct `#ffi` SDL3 calls in `horizon/platform/desktop.xu` (clipboard, custom cursors, borderless `HitTest`, min size, minimize/maximize/restore/raise, `LiveResize` event watch).

**Cutover steps**:
1. Add `"github.com/xulang-org/xudl"` dependency in `horizon/xu.xun`.
2. In `horizon/platform/desktop.xu`:
   - Import `xcompat #"github.com/xulang-org/xudl/compat"` (or directly `win #"github.com/xulang-org/xudl/window"`, `surf #"github.com/xulang-org/xudl/surface"`, `aud #"github.com/xulang-org/xudl/audio"`).
   - Replace `HostDesktopWindow` + `HD_SDL_BLOB` (`hd_sdl_*` `#ffi` symbols) with `xcompat.HorizonDesktopHost` (`horizon_open`, `present_rgba`, `set_hit_test`, `set_min_size`, `set_live_resize`, `clipboard_get`/`set`, `set_cursor_system`/`rgba`, `minimize`/`maximize`/`restore`/`raise`).
   - Replace `HostDesktopAudio` calls with `host.open_audio`, `host.submit_audio_pcm16`, `host.pause_audio`, `host.clear_audio`, `host.close_audio`.
3. Keep `horizon/platform/xuos_abi.xu` (`$xuos`) or point `horizon` at `xudl`'s `$xuos` backend (`xudl/backend/xuos_backend.xu`), which already implements the exact `XU_SYS_FB_*` / `XU_SYS_INPUT_POLL` / `XU_SYS_AUDIO_*` syscall ABI.

---

## 3. `xum` (`xum/graph/gpu_compute` & `xum/gpu_filter/codegen`)

**Current state**: Uses `#gpu`, `#gpu/layout`, `#gpu/video` in `xum/graph/gpu_compute/mod.xu` to probe compute capabilities and execute fused color-grading + 3D LUT + overlay + scale kernels on NV12/P010 video frames.

**Cutover steps**:
1. Add `"github.com/xulang-org/xudl"` dependency in `xum/xu.xun`.
2. Switch imports in `xum/graph/gpu_compute/mod.xu`:
   - `#gpu` / `#gpu/layout` / `#gpu/video` -> `gpu #"github.com/xulang-org/xudl/gpu"` (which provides all 25 `gpu/layout` pixel formats, `texture_layout_2d`/`3d`, `nv12_plane_descs`, `p010_plane_descs`, and `external_surface_caps`).
   - Replace `probe_gpu_compute_caps()` with `compat.probe_caps()` (`compat/xum_gpu.xu` returns the exact 10-field `GpuComputeCaps` struct).
3. **Shaders require zero edits**: `xum/gpu_filter/codegen/sdl_gpu.xu` emits MSL with uniform buffer at `buffer(0)`, sampled input planes/LUT/overlay at `texture(0..3)` + `sampler(0..3)`, and RW output planes at `texture(4..5)` — matching `xudl/backend/macos_metal.xu` compute binding offsets (`explicit_offset` after `num_samplers`).

---

## 4. `nexus` (`nexus/platform/present`, `nexus/platform/sdl_audio`, `nexus/rendering`)

**Current state**:
- `nexus` 3D & 2D renderers submit 56 MSL/SPIR-V/DXIL shaders via `#gpu` (`SDL3` shader binding conventions).
- `nexus/platform/sdl_audio/mod.xu` depends on native C plugin `nexus_audio.xulib` (`native/audio.c`) linked against SDL3, with `SDL_AUDIODRIVER=dummy` support for deterministic CI audio tests.

**Cutover steps**:
1. **Replace `nexus_audio.xulib` (C/SDL3) with pure-Xu `compat/nexus_audio.xu`**:
   - Delete or retire the C `#nexus_audio_native` dependency in `nexus/platform/sdl_audio/mod.xu`.
   - Re-export or delegate `raw_error_len`, `raw_error_byte`, `raw_open`, `raw_close`, `raw_pause`, `raw_queued`, `raw_submit`, `raw_clear`, `raw_driver_len`, `raw_driver_byte`, `checked` directly to `github.com/xulang-org/xudl/compat` (`compat/nexus_audio.xu`).
   - Both `SDL_AUDIODRIVER=dummy` and `XUDL_AUDIO_DRIVER=dummy` (plus `raw_open_dummy`) map to `xudl`'s deterministic lock-free SPSC dummy driver with zero C code.
2. **Switch `#gpu` & `#window` to `xudl/gpu` + `xudl/window`**:
   - Zero edits required to `nexus/rendering/three_d/shaders/*.msl`: `xudl`'s Metal backend implements reversed vertex buffer binding (`30 - slot`), uniform `buffer(0..)`, storage buffers after uniforms, sampled textures + samplers at `0..N`, MRT up to 4 color targets, `DEPTH32_FLOAT` Reverse-Z, and indirect draw / compute dispatch.
3. **Update `nexus/architecture.json`** (layer rules if enforced):
   - Permit `github.com/xulang-org/xudl/*` alongside stdlib in the `platform` layer so `platform/present` and `platform/audio` can import `xudl` cleanly.

---

## 5. Verification Before Cutover in Any Sibling Repo

Run `xudl`'s full verification suite locally:

```sh
make test
make smoke
make examples
otool -L build/ecosystem_switch_smoke
make check
make build-targets
```

Expected runtime linkage on macOS: **only `/usr/lib/libSystem.B.dylib`** (zero `libSDL3`, zero external frameworks linked at build time).
