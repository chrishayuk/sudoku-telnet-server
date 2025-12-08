.PHONY: help install dev-install run run-docker build test test-cov check lint format clean docker-build docker-run docker-stop docker-clean build publish publish-manual publish-test fly-deploy fly-logs fly-status example-telnet example-ws

# Variables
PYTHON := python3
PIP := $(PYTHON) -m pip
PYTEST := $(PYTHON) -m pytest
RUFF := ruff
MYPY := mypy
DOCKER_IMAGE := sudoku-telnet-server
DOCKER_TAG := latest
FLY_APP := sudoku-telnet-server

# Directories
SRC_DIR := .
TEST_DIR := tests
EXAMPLES_DIR := examples

# Default target
help:
	@echo "Sudoku Telnet Server - Available Commands"
	@echo "=========================================="
	@echo ""
	@echo "Setup & Installation:"
	@echo "  make install          - Install production dependencies"
	@echo "  make dev-install      - Install development dependencies"
	@echo ""
	@echo "Running:"
	@echo "  make run              - Run the server locally"
	@echo "  make run-docker       - Run the server in Docker"
	@echo ""
	@echo "Testing:"
	@echo "  make test             - Run tests"
	@echo "  make test-cov         - Run tests with coverage report"
	@echo "  make test-watch       - Run tests in watch mode"
	@echo ""
	@echo "Code Quality:"
	@echo "  make check            - Run all checks (lint + type check)"
	@echo "  make lint             - Run linter (flake8)"
	@echo "  make format           - Format code with black"
	@echo "  make format-check     - Check code formatting"
	@echo "  make type-check       - Run type checker (mypy)"
	@echo ""
	@echo "Docker:"
	@echo "  make docker-build     - Build Docker image"
	@echo "  make docker-run       - Run Docker container"
	@echo "  make docker-stop      - Stop Docker container"
	@echo "  make docker-clean     - Remove Docker container and image"
	@echo "  make docker-shell     - Open shell in running container"
	@echo ""
	@echo "Build & Publishing:"
	@echo "  make build            - Build distribution packages"
	@echo "  make publish          - Build and publish to PyPI (via GitHub trusted publishing)"
	@echo "  make publish-manual   - Build and publish to PyPI (manual with twine)"
	@echo "  make publish-test     - Build and publish to TestPyPI"
	@echo ""
	@echo "Deployment:"
	@echo "  make fly-deploy       - Deploy to Fly.io"
	@echo "  make fly-logs         - View Fly.io logs"
	@echo "  make fly-status       - Check Fly.io status"
	@echo "  make fly-open         - Open app in browser"
	@echo ""
	@echo "Examples:"
	@echo "  make example-telnet   - Run telnet example client"
	@echo "  make example-ws       - Run WebSocket example client"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean            - Remove generated files"
	@echo "  make clean-all        - Remove all generated files and caches"

# Setup & Installation
install:
	@echo "Installing production dependencies..."
	@if command -v uv >/dev/null 2>&1; then \
		uv pip install -e .; \
	else \
		$(PIP) install -e .; \
	fi

dev-install:
	@echo "Installing development dependencies..."
	@if command -v uv >/dev/null 2>&1; then \
		uv pip install -e ".[dev]"; \
	else \
		$(PIP) install -e ".[dev]"; \
	fi

# Running
run:
	@echo "Starting Sudoku server..."
	@echo "Telnet:    telnet localhost 8023"
	@echo "TCP:       nc localhost 8024"
	@echo "WebSocket: ws://localhost:8025/ws"
	@echo "WS-Telnet: ws://localhost:8026/ws"
	@echo ""
	@if command -v uv >/dev/null 2>&1; then \
		PYTHONPATH=. uv run --with chuk-protocol-server chuk-protocol-server server-launcher -c config.yaml; \
	else \
		PYTHONPATH=. python -m chuk_protocol_server.server_launcher -c config.yaml; \
	fi

run-direct:
	@echo "Starting Sudoku server (direct mode)..."
	$(PYTHON) -m sudoku_telnet_server.server

# Testing
test:
	@echo "Running tests..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run pytest $(TEST_DIR) -v; \
	else \
		$(PYTEST) $(TEST_DIR) -v; \
	fi

test-cov coverage:
	@echo "Running tests with coverage..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run pytest $(TEST_DIR) --cov=src --cov-report=term-missing --cov-report=html; \
	else \
		$(PYTEST) $(TEST_DIR) --cov=src --cov-report=term-missing --cov-report=html; \
	fi
	@echo ""
	@echo "Coverage report generated in htmlcov/index.html"

test-watch:
	@echo "Running tests in watch mode..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run pytest-watch $(TEST_DIR); \
	else \
		$(PYTHON) -m pytest_watch $(TEST_DIR); \
	fi

# Code Quality
check: lint typecheck test
	@echo ""
	@echo "✓ All checks passed!"

lint:
	@echo "Running linter..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run ruff check .; \
		uv run ruff format --check .; \
	elif command -v $(RUFF) >/dev/null 2>&1; then \
		$(RUFF) check .; \
		$(RUFF) format --check .; \
	else \
		echo "Ruff not found. Install with: pip install ruff"; \
		exit 1; \
	fi

format:
	@echo "Formatting code..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run ruff format .; \
		uv run ruff check --fix .; \
	elif command -v $(RUFF) >/dev/null 2>&1; then \
		$(RUFF) format .; \
		$(RUFF) check --fix .; \
	else \
		echo "Ruff not found. Install with: pip install ruff"; \
		exit 1; \
	fi

format-check:
	@echo "Checking code formatting..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run ruff format --check .; \
	elif command -v $(RUFF) >/dev/null 2>&1; then \
		$(RUFF) format --check .; \
	else \
		echo "Ruff not found. Install with: pip install ruff"; \
		exit 1; \
	fi

typecheck:
	@echo "Running type checker..."
	@if command -v uv >/dev/null 2>&1; then \
		uv run mypy || echo "Type check found issues (non-blocking)"; \
	elif command -v $(MYPY) >/dev/null 2>&1; then \
		$(MYPY) || echo "Type check found issues (non-blocking)"; \
	else \
		echo "MyPy not found. Install with: pip install mypy"; \
		exit 1; \
	fi

# Alias for typecheck
type-check: typecheck

# Docker
docker-build:
	@echo "Building Docker image..."
	docker build -t $(DOCKER_IMAGE):$(DOCKER_TAG) .

docker-run: docker-build
	@echo "Running Docker container..."
	@echo "Telnet:    telnet localhost 8023"
	@echo "TCP:       nc localhost 8024"
	@echo "WebSocket: ws://localhost:8025/ws"
	@echo "WS-Telnet: ws://localhost:8026/ws"
	@echo ""
	docker run -d --name $(DOCKER_IMAGE) \
		-p 8023:8023 \
		-p 8024:8024 \
		-p 8025:8025 \
		-p 8026:8026 \
		$(DOCKER_IMAGE):$(DOCKER_TAG)
	@echo "Container started. Use 'make docker-logs' to view logs."

docker-stop:
	@echo "Stopping Docker container..."
	docker stop $(DOCKER_IMAGE) || true
	docker rm $(DOCKER_IMAGE) || true

docker-logs:
	@echo "Showing Docker container logs..."
	docker logs -f $(DOCKER_IMAGE)

docker-shell:
	@echo "Opening shell in Docker container..."
	docker exec -it $(DOCKER_IMAGE) /bin/bash

docker-clean: docker-stop
	@echo "Removing Docker image..."
	docker rmi $(DOCKER_IMAGE):$(DOCKER_TAG) || true

# Build & Publishing
build:
	@echo "Building distribution packages..."
	@if command -v uv >/dev/null 2>&1; then \
		uv build; \
	else \
		$(PYTHON) -m build; \
	fi
	@echo ""
	@echo "Distribution packages created in dist/"
	@ls -lh dist/

publish: clean build
	@echo "Publishing to PyPI..."
	@echo ""
	@echo "Note: This target is designed for GitHub Actions with trusted publishing."
	@echo "For manual publishing, use 'make publish-manual' instead."
	@echo ""
	@if [ -z "$$GITHUB_ACTIONS" ]; then \
		echo "Error: Not running in GitHub Actions. Use 'make publish-manual' for manual publishing."; \
		exit 1; \
	fi
	@echo "Publishing via trusted publishing (OIDC)..."
	@if command -v uv >/dev/null 2>&1; then \
		uv publish; \
	else \
		$(PYTHON) -m twine upload --repository pypi dist/*; \
	fi

publish-manual: clean build
	@echo "Publishing to PyPI (manual)..."
	@echo ""
	@echo "You will be prompted for your PyPI credentials."
	@echo "Alternatively, set TWINE_USERNAME and TWINE_PASSWORD environment variables."
	@echo ""
	@if command -v uv >/dev/null 2>&1; then \
		uv publish --username __token__; \
	else \
		$(PYTHON) -m twine upload dist/*; \
	fi

publish-test: clean build
	@echo "Publishing to TestPyPI..."
	@echo ""
	@if command -v uv >/dev/null 2>&1; then \
		uv publish --publish-url https://test.pypi.org/legacy/; \
	else \
		$(PYTHON) -m twine upload --repository testpypi dist/*; \
	fi

# Deployment
fly-deploy:
	@echo "Deploying to Fly.io..."
	fly deploy

fly-logs:
	@echo "Showing Fly.io logs..."
	fly logs

fly-status:
	@echo "Checking Fly.io status..."
	fly status

fly-open:
	@echo "Opening Fly.io dashboard..."
	fly open

fly-ssh:
	@echo "Opening SSH session on Fly.io..."
	fly ssh console

# Examples
example-telnet:
	@echo "Running telnet example client (automated mode)..."
	$(PYTHON) $(EXAMPLES_DIR)/simple_client.py automated

example-telnet-interactive:
	@echo "Running telnet example client (interactive mode)..."
	$(PYTHON) $(EXAMPLES_DIR)/simple_client.py interactive

example-ws:
	@echo "Running WebSocket example client (automated mode)..."
	$(PYTHON) $(EXAMPLES_DIR)/websocket_client.py automated

example-ws-interactive:
	@echo "Running WebSocket example client (interactive mode)..."
	$(PYTHON) $(EXAMPLES_DIR)/websocket_client.py interactive

example-ws-solve:
	@echo "Running WebSocket example client (solve mode)..."
	$(PYTHON) $(EXAMPLES_DIR)/websocket_client.py solve

# Cleanup
clean:
	@echo "Cleaning generated files..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type f -name "*.pyo" -delete 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	rm -rf .pytest_cache .mypy_cache .ruff_cache .coverage htmlcov 2>/dev/null || true

clean-all: clean docker-clean
	@echo "Cleaning all files including Docker..."
	rm -rf venv env build dist .eggs 2>/dev/null || true
	find . -name '.DS_Store' -delete 2>/dev/null || true
	find . -name '*.log' -delete 2>/dev/null || true

# Development helpers
init-tests:
	@echo "Creating tests directory..."
	mkdir -p $(TEST_DIR)
	@echo "Creating test files..."
	@echo "# Test file for Sudoku server\nimport pytest\n\n# Add your tests here" > $(TEST_DIR)/test_sudoku.py
	@echo "Tests directory initialized!"

serve-coverage:
	@echo "Serving coverage report on http://localhost:8000..."
	cd htmlcov && $(PYTHON) -m http.server 8000

# Quick development workflow
dev: dev-install
	@echo "Development environment ready!"
	@echo "Run 'make run' to start the server"

quick-check: format lint
	@echo "Quick check complete!"

# CI/CD helpers
ci: dev-install check test
	@echo "CI pipeline complete!"

# Version info
version:
	@echo "Python version:"
	@$(PYTHON) --version
	@echo ""
	@echo "Pip version:"
	@$(PIP) --version
	@echo ""
	@echo "Installed packages:"
	@$(PIP) list | grep -E "(chuk-protocol-server|pytest|black|flake8|mypy|websockets)" || echo "  (none found)"
