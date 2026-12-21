# References & Acknowledgments

> **Maintenance Rule**: This file is audited and updated before every release (and whenever new algorithms, papers, protocols, or technical standards are introduced).

**`xudl`** (`github.com/xulang-org/xudl`) provides a unified pure-Xu windowing, input, audio, and GPU surface layer informed by the following platform and open specifications.

## Graphics, Windowing & Audio Standards

- **GPU APIs**: Khronos [*Vulkan Specification*](https://registry.khronos.org/vulkan/) and OpenGL; Apple Metal (`gpu/`, `backend/`).
- **Desktop Windowing & Display**: Wayland Protocol Specification, X11 ICCCM & EWMH (`window/`, `backend/`); Apple AppKit & Win32 APIs.
- **Audio Backends**: Apple CoreAudio, Windows WASAPI, Linux ALSA & PulseAudio (`audio/`).
- **Input & Peripherals**: USB-IF [*HID Usage Tables*](https://usb.org/hid) (`input/`, `events/`).
- **API Parity Reference**: Simple DirectMedia Layer (SDL3) capability mapping (`docs/SDL3_PARITY.md`).
