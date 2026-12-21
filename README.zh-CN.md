# `xudl` — 纯 Xu 平台扩展与跨平台孵化层

[English](README.md) · [简体中文](README.zh-CN.md)

`xudl`（`github.com/xulang-org/xudl`）在 **Plan B** 方案下补充 Xu 标准库的纯 Xu `#internal/platform` 驱动：

- **`xu` 标准库中的核心部分（`#internal/platform`）**：`#window`（含 `desktop.xu` 无边框/命中测试/剪贴板/光标）、`#audio/stream`（`CoreAudio` / `dummy` + `submit_pcm16_i64`）、`#gpu`、`#gpu/soft` 与 `#gpu/video` 均以纯 Xu 运行，**零 `libSDL3` 依赖**。
- **`xudl` 职责范围**：`input`（手柄/震动）、`sys`（显示器、电源、主题/区域设置、对话框、URL）、`app`（主线程循环辅助工具）、`compat`（面向 `horizon`、`xum`、`nexus` 的下游迁移辅助模块），以及跨平台 Vulkan/D3D12 后端孵化。
- **零 `libSDL3` 且零 C/ObjC 源文件**：所有操作系统调用均通过 Xu `#ffi` 与 Ring-3 XuOS 系统调用完成。

## 包结构

| 包名 | 职责 |
| :--- | :--- |
| `core` | 几何类型（`Rect`、`FRect`、`Color`）、像素格式转换与位块传输（blitting）、单调时钟、无锁 C 堆 `SpscRing`、后端错误槽 |
| `events` | 可移植 HID 扫描码/键码映射（macOS/Linux/Windows）、鼠标/触控/手柄常量、有界且经 UTF-8/IME 校验的 `Queue` |
| `backend` | 共享跨平台描述符契约与各操作系统后端（`$macos`、`$linux`、`$windows`、`$xuos`） |
| `window` | 窗口生命周期、HiDPI、安全区域、无边框 `HitTest`、`LiveResize`、IME 文本输入、相对指针、剪贴板、光标 |
| `surface` | 零 GPU RGBA8 软件帧缓冲呈现（`CGImage`/`CALayer`、`wl_shm`/`XPutImage`、`StretchDIBits`、XuOS 零拷贝环形缓冲） |
| `audio` | 低延迟 PCM16/F32 音频播放流（`CoreAudio`、`ALSA`/`PipeWire`、`WASAPI` 及确定性 `dummy` 驱动） |
| `gpu` | 显式现代 GPU 抽象（`Device`、`Buffer`、`TransferBuffer`、`Texture`/`3D`/`Array`/`Cube`、`Sampler`、`Shader`、`GraphicsPipeline`、`ComputePipeline`、`CommandEncoder`、`Swapchain`、`Fence`、`Readback`、`layout`、`video`） |
| `input` | 游戏手柄枚举/轮询与震动（`GameController`、Linux `jsdev`、Windows `XInput`） |
| `sys` | 显示器、电源/电池状态、系统主题/区域设置、原生消息框与文件对话框、URL 打开 |
| `app` | 主线程守卫与按帧步调控制的应用循环辅助工具 |
| `compat` | 面向 `horizon`、`nexus` 与 `xum` 的直接替换切换辅助模块 |

## 快速开始

```sh
make test
make smoke
make check
make build-targets
```

## 文档与生态切换

- [SDL3 对齐矩阵](docs/SDL3_PARITY.md) — 对照 `xu/src/internal/sdl/abi.xu`、`horizon`、`xum` 与 `nexus` 的完整能力映射。
- [生态迁移指南](docs/ECOSYSTEM_MIGRATION.md) — 将 `xu`、`horizon`、`xum` 与 `nexus`（包括退役 `nexus_audio.xulib` 和 `libSDL3`）切换至 `xudl` 的分步说明。
- [生态切换冒烟测试](examples/ecosystem_switch_smoke.xu) — 单二进制端到端冒烟测试，覆盖全目标平台上的 `horizon` 桌面宿主、`xum` 无头 GPU 计算、`nexus` 3D GPU + `compat/nexus_audio` 以及外设/系统查询。


## 参考文献与致谢

本仓库涉及的学术论文、技术规范与开放标准完整致谢清单见 [REFERENCES.md](REFERENCES.md)（每次正式发布前强制核对并更新）。

## 许可证

本项目采用 [Xu Commercial License 1.0](LICENSE) 商业授权协议（个人学习、非商业与评估用途免费；任何商业、企业、生产环境使用及 AI/ML 训练与数据挖掘均需获取书面商业授权，详见 [xulang.org](https://xulang.org)）。
