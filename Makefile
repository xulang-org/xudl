HOST_XU_ROOT ?= $(abspath ../xu)
HOST_XU_BIN := $(HOST_XU_ROOT)/bin/xu
ifeq ($(origin XU), undefined)
ifneq ($(wildcard $(HOST_XU_BIN)),)
XU := $(HOST_XU_BIN)
export XU_ROOT := $(HOST_XU_ROOT)
export XU_STDLIB_ROOT := $(HOST_XU_ROOT)/src
export XUPATH := $(HOST_XU_ROOT)/src
else
XU := xu
endif
endif

CHECK_TARGETS := macos-arm64 macos-x64 linux-x64 linux-arm64 linux-riscv64 linux-loongarch64 windows-x64 windows-arm64 xuos-x64 xuos-arm64
BUILD_TARGETS := macos-arm64 macos-x64 linux-x64 linux-arm64 windows-x64 windows-arm64 xuos-x64 xuos-arm64

.PHONY: all test smoke examples check build-targets clean

all: test

test:
	$(XU) run tests/core_events_test.xu
	$(XU) run tests/metal_gpu_test.xu
	$(XU) run tests/macos_sys_input_test.xu

smoke:
	$(XU) run examples/window_surface_demo.xu -- --smoke
	$(XU) run examples/audio_synth_demo.xu -- --smoke
	$(XU) run examples/metal_triangle_demo.xu -- --smoke
	$(XU) run examples/sys_dialogs_demo.xu -- --smoke
	$(XU) run examples/ecosystem_switch_smoke.xu -- --smoke

examples:
	@mkdir -p build
	$(XU) build examples/window_surface_demo.xu -o build/window_surface_demo
	$(XU) build examples/audio_synth_demo.xu -o build/audio_synth_demo
	$(XU) build examples/metal_triangle_demo.xu -o build/metal_triangle_demo
	$(XU) build examples/sys_dialogs_demo.xu -o build/sys_dialogs_demo
	$(XU) build examples/ecosystem_switch_smoke.xu -o build/ecosystem_switch_smoke

check:
	@for t in $(CHECK_TARGETS); do \
		echo "=== xu check --target=$$t ==="; \
		$(XU) check --target=$$t examples/ecosystem_switch_smoke.xu || exit 1; \
	done
	@echo "PASS: all 10 targets checked cleanly"

build-targets:
	@mkdir -p build/targets
	@for t in $(BUILD_TARGETS); do \
		echo "=== xu build --target=$$t ==="; \
		$(XU) build --target=$$t examples/ecosystem_switch_smoke.xu -o build/targets/ecosystem_$$t || exit 1; \
	done
	@echo "PASS: all 8 native targets built cleanly"

clean:
	rm -rf build a.out
