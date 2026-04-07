BINARY_NAME = mokr
INSTALL_DIR = $(HOME)/.mokr

.PHONY: all build install start stop clean

all: build install

build:
	@echo "🛠 Compiling $(BINARY_NAME) in release mode..."
	@swift build -c release

install: build
	@echo "🥷 Stashing binary in $(INSTALL_DIR)..."
	@mkdir -p $(INSTALL_DIR)
	@cp .build/release/$(BINARY_NAME) $(INSTALL_DIR)/
	@echo "✅ Installed! Binary located at $(INSTALL_DIR)/$(BINARY_NAME)"

start:
	@echo "🚀 Starting $(BINARY_NAME) in background..."
	@killall $(BINARY_NAME) 2>/dev/null || true
	@nohup $(INSTALL_DIR)/$(BINARY_NAME) > /dev/null 2>&1 &
	@echo "✅ $(BINARY_NAME) is live."

stop:
	@echo "🛑 Stopping $(BINARY_NAME)..."
	@killall $(BINARY_NAME) 2>/dev/null || true

clean: stop
	@echo "扫 Cleaning artifacts..."
	@rm -rf .build
	@rm -f $(INSTALL_DIR)/$(BINARY_NAME)
	