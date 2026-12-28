# The harbor master's console.   cd admin && make help
SHELL := /bin/bash
.DEFAULT_GOAL := help
.PHONY: help test save-images

help: ## Show this help
	@echo ""; echo "  🧭 Harbor master's console"; echo ""
	@awk 'BEGIN{FS=":.*## "} /^[a-zA-Z0-9_-]+:.*## /{printf "  \033[36m%-14s\033[0m %s\n",$$1,$$2}' $(MAKEFILE_LIST)
	@echo ""

test: ## Dry run: do all six quests with the solutions, including the usual mistakes (about 2 minutes)
	@bash test-lab.sh

save-images: ## Save the base images to admin/out/base-images-<cpu>.tar, for USB sticks
	@bash save-images.sh
