# ============================================
# Dotfiles Makefile
# ============================================

.PHONY: all install herdr herdr-app wezterm nvim shell macparakeet macparakeet-export deps uninstall help

all: install

install: ## Install all configurations
	@./install.sh install

herdr: ## Install only herdr configuration
	@./install.sh herdr

herdr-app: ## Install only herdr app configuration
	@./install.sh herdr-app

wezterm: ## Install only WezTerm configuration
	@./install.sh wezterm

nvim: ## Install Neovim config and the CLIs it uses
	@./install.sh nvim

shell: ## Install zoxide, zsh-autosuggestions, and zsh-syntax-highlighting
	@./install.sh shell

macparakeet: ## Install MacParakeet and apply its tracked settings
	@./install.sh macparakeet

macparakeet-export: ## Save this Mac's MacParakeet settings into the repo
	@./install.sh macparakeet-export

deps: ## Check which tool CLIs are installed
	@./install.sh deps

uninstall: ## Remove symlinks
	@./install.sh uninstall

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'
