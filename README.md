# `xudl` — Pure-Xu Platform Extension & Cross-Platform Incubation Layer

[English](README.md) · [简体中文](README.zh-CN.md)

`xudl` (`github.com/xulang-org/xudl`) complements the Xu standard library's pure-Xu `#internal/platform` driver under **Plan B**:

- **Core in `xu` stdlib (`#internal/platform`)**: `#window` (including `desktop.xu` borderless/hit-test/clipboard/cursors), `#audio/stream` (`CoreAudio` / `dummy` + `submit_pcm16_i64`), `#gpu`, `#gpu/soft`, and `#gpu/video` run in pure Xu with **zero `libSDL3` dependency**.
- **`xudl` scope**: `input` (gamepad/rumble), `sys` (displays, power, theme/locale, dialogs, URL), `app` (main-thread loop helpers), `compat` (downstream migration helpers for `horizon`, `xum`, `nexus`), and cross-platform Vulkan/D3D12 backend incubation.
- **Zero `libSDL3` & zero C/ObjC source files**: all OS calls go through Xu `#ffi` and Ring-3 XuOS syscalls.

## Packages

| Package | Responsibility |
| :--- | :--- |
| `core` | Geometry (`Rect`, `FRect`, `Color`), pixel format conversions & blitting, monotonic clock, lock-free C-heap `SpscRing`, backend error slots |
| `events` | Portable HID scancode/keycode maps (macOS/Linux/Windows), mouse/touch/gamepad constants, bounded UTF-8/IME-validated `Queue` |
| `backend` | Shared cross-platform descriptor contract + OS backends (`$macos`, `$linux`, `$windows`, `$xuos`) |
| `window` | Window lifecycle, HiDPI, safe area, borderless `HitTest`, `LiveResize`, IME text input, relative pointer, clipboard, cursors |
| `surface` | Zero-GPU RGBA8 software framebuffer presentation (`CGImage`/`CALayer`, `wl_shm`/`XPutImage`, `StretchDIBits`, XuOS zero-copy ring) |
| `audio` | Low-latency PCM16/F32 audio playback streams (`CoreAudio`, `ALSA`/`PipeWire`, `WASAPI`, plus deterministic `dummy` driver) |
| `gpu` | Explicit modern GPU abstraction (`Device`, `Buffer`, `TransferBuffer`, `Texture`/`3D`/`Array`/`Cube`, `Sampler`, `Shader`, `GraphicsPipeline`, `ComputePipeline`, `CommandEncoder`, `Swapchain`, `Fence`, `Readback`, `layout`, `video`) |
| `input` | Gamepad enumeration/polling & rumble (`GameController`, Linux `jsdev`, Windows `XInput`) |
| `sys` | Displays, power/battery status, system theme/locale, native message boxes & file dialogs, URL open |
| `app` | Main-thread guard & frame-paced application loop helpers |
| `compat` | Drop-in cutover helpers for `horizon`, `nexus`, and `xum` |

## Quick Start

```sh
make test
make smoke
make check
make build-targets
```

## Documentation & Ecosystem Cutover

- [SDL3 Parity Matrix](docs/SDL3_PARITY.md) — complete capability mapping against `xu/src/internal/sdl/abi.xu`, `horizon`, `xum`, and `nexus`.
- [Ecosystem Migration Guide](docs/ECOSYSTEM_MIGRATION.md) — step-by-step instructions to switch `xu`, `horizon`, `xum`, and `nexus` (including retiring `nexus_audio.xulib` and `libSDL3`) to `xudl`.
- [Ecosystem Switch Smoke](examples/ecosystem_switch_smoke.xu) — single-binary end-to-end smoke test covering `horizon` desktop host, `xum` headless GPU compute, `nexus` 3D GPU + `compat/nexus_audio`, and peripherals/sys queries across all targets.


## References & Acknowledgments

See [REFERENCES.md](REFERENCES.md) for the academic papers, technical specifications, and standards cited by this repository (audited and updated before every release).

## License

Licensed under the [Xu Commercial License 1.0](LICENSE) (free for personal, non-commercial, and evaluation use; commercial, production, and AI/ML training uses require a separate written commercial license — see [xulang.org](https://xulang.org)).
