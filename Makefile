
BUNDLE     := nvim-bundle.tar.gz
CONFIG_DIR := $(HOME)/.config/nvim
PLUGIN_DIR := $(HOME)/.local/share/nvim/site

.PHONY: bundle
bundle:
	@echo "==> Bundling Neovim config and plugins into $(BUNDLE) ..."
	@tar -czf "$(BUNDLE)" \
		--exclude="$(CONFIG_DIR)/$(BUNDLE)" \
		--exclude="$(CONFIG_DIR)/.git*" \
		--exclude="$(CONFIG_DIR)/.git/*" \
		-C "$(HOME)" \
		".config/nvim" \
		$(shell [ -d "$(PLUGIN_DIR)" ] && echo '".local/share/nvim/site"' || true)
	@echo "==> Done. Transfer $(CONFIG_DIR)/$(BUNDLE) to the target machine."
