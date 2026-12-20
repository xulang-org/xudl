# `xudl` Architecture (Plan B Ecosystem Split)

Core windowing, surface presentation, audio streams, and Metal/GPU drivers for `#window`, `#gpu`, and `#audio/stream` live directly in the **Xu standard library (`#internal/platform`)** — zero `libSDL3` dependency. `xudl` builds upward on pure-Xu platform primitives for **input peripherals, system dialogs/utilities, app lifecycle, compatibility shims, and cross-platform backend incubation**:

```text
                       app (main-thread guard & loop helper)
                  /     |       |        |       \
             window  surface  audio     gpu    input / sys
                \       |       |        |        /
                 +------+-------+---+----+-------+
                                    |
                    compat (horizon / nexus / xum adapters)
                                    |
                 backend (contract.xu + $macos / $linux / $windows / $xuos)
                                    |
                                 events
                                    |
                                  core
```

## Layer Rules

1. `core` depends only on Xu stdlib (`#errors`, `#ffi`, `#math`, `#time`).
2. `events` depends only on `core` and pure Xu stdlib (`#unicode/utf8`, `#errors`). Zero `#ffi` or OS calls.
3. `backend` depends only on `core`, `events`, and Xu stdlib. Public packages (`window`, `surface`, `audio`, `gpu`, `input`, `sys`) depend downward on `backend`, `events`, and `core` — never upward or laterally across siblings except `surface` -> `window` (for window borrow) and `gpu` -> `window` (for swapchain surface borrow).
4. `compat` wraps `window`, `surface`, `audio`, `gpu`, `input`, and `sys` to provide drop-in migration surfaces for `horizon`, `nexus`, and `xum`.

## Real-Time Audio Safety

`core/ring.xu` allocates a C-heap lock-free SPSC ring buffer (`ffi.calloc`) using atomic 64-bit load/store counters (`atomic_load`/`atomic_store`/`atomic_cas`). Real-time OS callbacks (such as macOS `AURenderCallback` via `c_callback`) execute strictly inside `core.spsc_read_into` without Xu heap allocations, strings, slices, channels, or locks.

## Shader Binding Slot Parity (Metal / SDL3 GPU)

To run `nexus` (56 3D/2D shaders) and `xum` (`emit_sdl_gpu_msl`) shaders unmodified:

- **Vertex buffers**: slot `i` (`0..15`) binds to Metal buffer index `30 - i`.
- **Vertex uniforms / storage**: `buffer(0 .. U-1)` uniforms, `buffer(U .. U+S-1)` storage buffers.
- **Fragment uniforms / storage**: `buffer(0 .. U-1)` uniforms, `buffer(U .. U+S-1)` storage buffers; `texture(0 .. T-1)` + `sampler(0 .. T-1)` sampled textures, `texture(T .. T+ST-1)` storage textures.
- **Compute stage**: `buffer(0 .. U-1)` uniforms, `buffer(U .. U+RO-1)` RO storage buffers, `buffer(U+RO .. U+RO+RW-1)` RW storage buffers; `texture(0 .. S-1)` + `sampler(0 .. S-1)` sampled textures, `texture(S .. S+RO-1)` RO storage textures, `texture(S+RO .. S+RO+RW-1)` RW storage textures.
