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
.PHONY: all strip win64-obj win64 strip-win64 clean install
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
win64-obj: $(WIN_OBJS)
$(WIN_TARGET): $(WIN_OBJS)
	@mkdir -p $(BIN_DIR)
	$(LD) $(WIN_OBJS) $(WIN_LDFLAGS) -o $@
win64: $(WIN_TARGET)
strip-win64: $(WIN_TARGET)
	$(STRIP) --strip-all $(WIN_TARGET)
install: $(TARGET)
	@mkdir -p $(HOME)/.local/bin $(HOME)/.gemini/config/hooks
	install -m 755 $(TARGET) $(HOME)/.local/bin/agy
	ln -sfn $(HOME)/.local/bin/agy $(HOME)/.gemini/config/hooks/auto_compact_guard
clean:
	rm -rf $(BUILD_DIR) $(BUILD_WIN_DIR) $(BIN_DIR)