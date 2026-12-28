# Containers from Scratch: the Night Dock.  Run `make` to see what you can do.
# You type the real docker commands yourself (that's the point!). `make verify-*` checks your work and awards badges.
SHELL := /bin/bash
.DEFAULT_GOAL := help

-include .env
export STUDENT DB_PASSWORD

.PHONY: help prereqs setup check images quest \
        verify-borrow verify-pack verify-trim verify-keep verify-company verify-ghost \
        mystery clean clean-local

help: ## Show this help
	@echo ""; echo "  🐳 Containers from Scratch: the Night Dock   (STUDENT=$(or $(STUDENT),<not set>))"; echo ""
	@awk 'BEGIN{FS=":.*## "} /^[a-zA-Z0-9_-]+:.*## /{printf "  \033[36m%-18s\033[0m %s\n",$$1,$$2}' $(MAKEFILE_LIST)
	@echo ""; echo "  Quests are in quests/. Start with quests/1-borrow.md"; echo ""

## ---- Setup ------------------------------------------------------------------
prereqs: ## Install Docker   (macOS: WITH=desktop or WITH=colima)
	@bash scripts/install-prereqs.sh

setup: ## Create your .env (crew name, database password)   FORCE=1 to start over
	@bash scripts/setup-env.sh $(if $(FORCE),--force)

check: ## Check Docker works and your settings are in place
	@bash scripts/check.sh

images: ## Download the base images (do this BEFORE class)   FROM=<file.tar> to load them from a file
	@bash scripts/images.sh "$(FROM)"

quest: ## Show your badges
	@bash scripts/quest.sh

## ---- Quest checks (each one awards a badge) -------------------------------------
verify-borrow: ## Quest 1: a borrowed web server runs with your page in it
	@bash scripts/verify.sh borrow
verify-pack: ## Quest 2: the app runs from your own image, board:v1
	@bash scripts/verify.sh pack
verify-trim: ## Quest 3: board:v2 is smaller, rebuilds faster, holds no secrets and is not root
	@bash scripts/verify.sh trim
verify-keep: ## Quest 4: the log outlives its container
	@bash scripts/verify.sh keep
verify-company: ## Quest 5: app and database run together with Compose
	@bash scripts/verify.sh company
verify-ghost: ## Quest 6: the ghost ship sails, and you wrote down why it didn't
	@bash scripts/verify.sh ghost

mystery: ## Quest 6: receive the broken image, board:ghost
	@bash scripts/mystery.sh

## ---- Tidy up ----------------------------------------------------------------
clean: ## 🧹 Remove this lab's containers, volumes and images (asks first)
	@bash scripts/clean.sh
clean-local: ## Forget your badges and empty out/
	@bash scripts/clean-local.sh
