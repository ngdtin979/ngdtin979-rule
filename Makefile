NASM := nasm
LD := ld
STRIP := strip
NASMFLAGS := -f elf64 -Werror -I .
NASMWINFLAGS := -f win64 -DWIN64 -Werror -I .
LDFLAGS := -dynamic-linker /lib64/ld-linux-x86-64.so.2 -lc -lcurl
WIN_LIB_PATH := $(if $(wildcard /ucrt64/lib/libkernel32.a),-L/ucrt64/lib,)
WIN_LDFLAGS := -e _start --subsystem console --allow-multiple-definition $(WIN_LIB_PATH) -lucrtbase -lkernel32 -lws2_32 -lwinhttp -lshell32
BUILD_DIR := build
BUILD_WIN_DIR := build-win64
BIN_DIR := bin
LIB_OBJS := \
	$(BUILD_DIR)/sha256.o \
	$(BUILD_DIR)/strbuf.o \
	$(BUILD_DIR)/json.o \
	$(BUILD_DIR)/http_client.o \
	$(BUILD_DIR)/hook_compact.o \
	$(BUILD_DIR)/providers.o \
	$(BUILD_DIR)/models_sync.o \
	$(BUILD_DIR)/proxy_trans.o \
	$(BUILD_DIR)/proxy.o \
	$(BUILD_DIR)/cli.o
OBJS := $(LIB_OBJS) $(BUILD_DIR)/main.o
WIN_LIB_OBJS := \
	$(BUILD_WIN_DIR)/sha256.obj \
	$(BUILD_WIN_DIR)/strbuf.obj \
	$(BUILD_WIN_DIR)/json.obj \
	$(BUILD_WIN_DIR)/win64_rt.obj \
	$(BUILD_WIN_DIR)/win64_http.obj \
	$(BUILD_WIN_DIR)/hook_compact.obj \
	$(BUILD_WIN_DIR)/providers.obj \
	$(BUILD_WIN_DIR)/models_sync.obj \
	$(BUILD_WIN_DIR)/proxy_trans.obj \
	$(BUILD_WIN_DIR)/proxy.obj \
	$(BUILD_WIN_DIR)/cli.obj
WIN_OBJS := $(WIN_LIB_OBJS) $(BUILD_WIN_DIR)/main.obj
TARGET := $(BIN_DIR)/agy
WIN_TARGET := $(BIN_DIR)/agy.exe
TEST_BINS := $(BIN_DIR)/stub_upstream $(BIN_DIR)/stub_native_agy $(BIN_DIR)/pty_run $(BIN_DIR)/test_unit
WIN_TEST_BINS := $(BIN_DIR)/stub_upstream.exe $(BIN_DIR)/stub_native_agy.exe $(BIN_DIR)/test_unit.exe
.PHONY: all strip strip-win64 test test-bins test-win64 win64-obj win64 win64-test-bins clean install
all: $(TARGET)
$(BUILD_DIR)/%.o: src/%.asm src/abi.inc
	@mkdir -p $(BUILD_DIR)
	$(NASM) $(NASMFLAGS) $< -o $@
$(TARGET): $(OBJS)
	@mkdir -p $(BIN_DIR)
	$(LD) $(OBJS) $(LDFLAGS) -o $@
strip: $(TARGET)
	$(STRIP) --strip-all $(TARGET)
$(BUILD_WIN_DIR)/%.obj: src/%.asm src/abi.inc
	@mkdir -p $(BUILD_WIN_DIR)
	$(NASM) $(NASMWINFLAGS) $< -o $@
$(BUILD_WIN_DIR)/stub_upstream.obj: tests/stub_upstream.asm src/abi.inc
	@mkdir -p $(BUILD_WIN_DIR)
	$(NASM) $(NASMWINFLAGS) $< -o $@
$(BUILD_WIN_DIR)/stub_native_agy.obj: tests/stub_native_agy.asm src/abi.inc
	@mkdir -p $(BUILD_WIN_DIR)
	$(NASM) $(NASMWINFLAGS) $< -o $@
$(BUILD_WIN_DIR)/test_unit.obj: tests/test_unit.asm src/abi.inc
	@mkdir -p $(BUILD_WIN_DIR)
	$(NASM) $(NASMWINFLAGS) $< -o $@
win64-obj: $(WIN_OBJS) $(BUILD_WIN_DIR)/stub_upstream.obj $(BUILD_WIN_DIR)/stub_native_agy.obj $(BUILD_WIN_DIR)/test_unit.obj
$(WIN_TARGET): $(WIN_OBJS)
	@mkdir -p $(BIN_DIR)
	$(LD) $(WIN_OBJS) $(WIN_LDFLAGS) -o $@
$(BIN_DIR)/stub_upstream.exe: $(BUILD_WIN_DIR)/stub_upstream.obj $(BUILD_WIN_DIR)/strbuf.obj $(BUILD_WIN_DIR)/json.obj $(BUILD_WIN_DIR)/win64_rt.obj
	@mkdir -p $(BIN_DIR)
	$(LD) $^ $(WIN_LDFLAGS) -o $@
$(BIN_DIR)/stub_native_agy.exe: $(BUILD_WIN_DIR)/stub_native_agy.obj $(BUILD_WIN_DIR)/win64_rt.obj
	@mkdir -p $(BIN_DIR)
	$(LD) $^ $(WIN_LDFLAGS) -o $@
$(BIN_DIR)/test_unit.exe: $(BUILD_WIN_DIR)/test_unit.obj $(WIN_LIB_OBJS)
	@mkdir -p $(BIN_DIR)
	$(LD) $^ $(WIN_LDFLAGS) -o $@
win64: $(WIN_TARGET)
strip-win64: $(WIN_TARGET)
	$(STRIP) --strip-all $(WIN_TARGET)
win64-test-bins: $(WIN_TARGET) $(WIN_TEST_BINS)
test-win64: win64-test-bins
	bash tests/test_win64.sh
$(BUILD_DIR)/stub_upstream.o: tests/stub_upstream.asm src/abi.inc
	@mkdir -p $(BUILD_DIR)
	$(NASM) $(NASMFLAGS) $< -o $@
$(BIN_DIR)/stub_upstream: $(BUILD_DIR)/stub_upstream.o $(BUILD_DIR)/strbuf.o $(BUILD_DIR)/json.o
	@mkdir -p $(BIN_DIR)
	$(LD) $^ $(LDFLAGS) -o $@
$(BUILD_DIR)/stub_native_agy.o: tests/stub_native_agy.asm src/abi.inc
	@mkdir -p $(BUILD_DIR)
	$(NASM) $(NASMFLAGS) $< -o $@
$(BIN_DIR)/stub_native_agy: $(BUILD_DIR)/stub_native_agy.o
	@mkdir -p $(BIN_DIR)
	$(LD) $^ -dynamic-linker /lib64/ld-linux-x86-64.so.2 -lc -o $@
$(BUILD_DIR)/pty_run.o: tests/pty_run.asm src/abi.inc
	@mkdir -p $(BUILD_DIR)
	$(NASM) $(NASMFLAGS) $< -o $@
$(BIN_DIR)/pty_run: $(BUILD_DIR)/pty_run.o
	@mkdir -p $(BIN_DIR)
	$(LD) $^ -dynamic-linker /lib64/ld-linux-x86-64.so.2 -lc -o $@
$(BUILD_DIR)/test_unit.o: tests/test_unit.asm src/abi.inc
	@mkdir -p $(BUILD_DIR)
	$(NASM) $(NASMFLAGS) $< -o $@
$(BIN_DIR)/test_unit: $(BUILD_DIR)/test_unit.o $(LIB_OBJS)
	@mkdir -p $(BIN_DIR)
	$(LD) $^ $(LDFLAGS) -o $@
test-bins: $(TARGET) $(TEST_BINS)
test: test-bins
	bash tests/test_bootstrap.sh
install: $(TARGET)
	@mkdir -p $(HOME)/.local/bin $(HOME)/.gemini/config/hooks
	install -m 755 $(TARGET) $(HOME)/.local/bin/agy
	ln -sfn $(HOME)/.local/bin/agy $(HOME)/.gemini/config/hooks/auto_compact_guard
clean:
	rm -rf $(BUILD_DIR) $(BUILD_WIN_DIR) $(BIN_DIR)