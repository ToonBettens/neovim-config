# =============================================================================
# Neovim bundle Makefile
#
#   make bundle       — pack config + plugins + this Makefile into BUNDLE
#   make deploy       — install config + plugins from this bundle (no auto-backup)
#   make backup       — bundle the *current live* config into BACKUP_DIR (manual)
#   make restore      — pick a backup bundle from BACKUP_DIR and deploy it
#   make clean        — remove the local bundle file
# =============================================================================
#
# Bundle layout (inside every .tar.gz):
#
#   Makefile
#   .config/nvim/             ← unpacks to $HOME/.config/nvim on deploy
#   .local/share/nvim/site/   ← unpacks to $HOME/.local/share/nvim/site on deploy
#
# Workflow on the server:
#
#   1. mkdir temp-deploy && tar xzf nvim-bundle.tar.gz -C temp-deploy/   ← Makefile lands at top level
#   2. cd temp-deploy/
#   3. make backup            ← optional but recommended — snapshot current state first)
#   4. make deploy
#
# Restore workflow:
#
#   1. make restore           ← lists backups, you choose one
#      — under the hood: unpacks chosen bundle into a temp dir, runs make deploy
#
# =============================================================================

BUNDLE     := nvim-bundle.tar.gz
BACKUP_DIR := $(HOME)/.local/share/nvim/bundles

CONFIG_SRC  := .config/nvim
PLUGIN_SRC  := .local/share/nvim/site

CONFIG_DEST := $(HOME)/.config/nvim
PLUGIN_DEST := $(HOME)/.local/share/nvim/site


.PHONY: bundle deploy backup restore clean

# _mkbundle: shared tar logic (called with BUNDLE_OUT and BUNDLE_SRC_ROOT)
#    Not a target — used as a macro via $(call _mkbundle, out, src_root)
#    src_root must contain the Makefile at its top level already.
define _mkbundle
	@test -d "$(2)/$(CONFIG_SRC)" \
		|| (echo "ERROR: $(2)/$(CONFIG_SRC) not found"; exit 1)
	@echo "--> Packing $(1) ..."
	@tar -czf "$(1)" \
		--exclude="$(CONFIG_SRC)/.git*" \
		--exclude="$(CONFIG_SRC)/*.tar.gz" \
		-C "$(2)" \
		"$(CONFIG_SRC)" \
		$(if $(wildcard $(2)/$(PLUGIN_SRC)),"$(PLUGIN_SRC)",) \
		-C "$(CURDIR)" \
		Makefile
endef


bundle:
	@echo "==> Bundling current config into $(BUNDLE) ..."
	$(call _mkbundle,$(BUNDLE),$(HOME))
	@echo ""
	@echo "==> Done: $(BUNDLE)"
	@echo "    Transfer to the target and run:"
	@echo "      mkdir temp-deploy && tar xzf $(BUNDLE) -C temp-deploy/"
	@echo "      cd temp-deploy/ && make deploy"


deploy:
	@echo "==> Deploying Neovim config + plugins ..."
	@echo "    Source : $$(pwd)"
	@echo "    Config : $(CONFIG_DEST)"
	@echo "    Plugins: $(PLUGIN_DEST)"
	@echo ""
	@test -d "$(CONFIG_SRC)" \
		|| (echo "ERROR: $(CONFIG_SRC) not found in $$(pwd) — are you inside the unpacked bundle?"; exit 1)
	@echo "--> Removing existing config ..."
	@rm -rf "$(CONFIG_DEST)"
	@echo "--> Installing config ..."
	@mkdir -p "$(dir $(CONFIG_DEST))"
	@cp -r "$(CONFIG_SRC)" "$(CONFIG_DEST)"
	@if [ -d "$(PLUGIN_SRC)" ]; then \
		echo "--> Installing plugins ..."; \
		rm -rf "$(PLUGIN_DEST)" || true; \
		mkdir -p "$(PLUGIN_DEST)"; \
		cp -r "$(PLUGIN_SRC)/." "$(PLUGIN_DEST)"; \
	else \
		echo "--> No plugins in bundle — skipping plugin install."; \
	fi
	@echo ""
	@echo "==> Deploy complete. Run 'nvim' to verify."
	@echo "    To undo: make restore  (if you made a backup first)"


backup:
	@echo "==> Backing up current live config ..."
	@test -d "$(CONFIG_DEST)" \
		|| (echo "ERROR: $(CONFIG_DEST) does not exist — nothing to back up."; exit 1)
	@mkdir -p "$(BACKUP_DIR)"
	$(call _mkbundle,$(BACKUP_DIR)/nvim-backup-$$(date +%Y%m%d_%H%M%S).tar.gz,$(HOME))
	@echo ""
	@echo "==> Backup saved to $(BACKUP_DIR)/"
	@ls -1t "$(BACKUP_DIR)"/*.tar.gz | sed 's/^/    /'


restore:
	@echo "==> Available backups in $(BACKUP_DIR):"
	@echo ""
	@BACKUPS=$$(ls -1t "$(BACKUP_DIR)"/*.tar.gz 2>/dev/null); \
	if [ -z "$$BACKUPS" ]; then \
		echo "    No backups found in $(BACKUP_DIR)."; \
		echo "    Run 'make backup' before deploying to create one."; \
		exit 1; \
	fi; \
	i=1; \
	for f in $$BACKUPS; do \
		echo "    $$i) $$(basename $$f)"; \
		i=$$((i+1)); \
	done; \
	echo ""; \
	printf "    Choose a backup [1]: "; \
	read CHOICE; \
	CHOICE=$${CHOICE:-1}; \
	CHOSEN=$$(echo "$$BACKUPS" | sed -n "$${CHOICE}p"); \
	if [ -z "$$CHOSEN" ]; then \
		echo "ERROR: Invalid choice."; exit 1; \
	fi; \
	echo ""; \
	echo "==> Restoring from $$(basename $$CHOSEN) ..."; \
	TMPDIR=$$(mktemp -d); \
	trap "rm -rf $$TMPDIR" EXIT; \
	tar xzf "$$CHOSEN" -C "$$TMPDIR"; \
	$(MAKE) -C "$$TMPDIR" deploy; \
	echo "==> Restore complete."


clean:
	@rm -f "$(BUNDLE)"
	@echo "==> Removed $(BUNDLE)."
