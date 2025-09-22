.PHONY: install test lint format type-check quality clean dev-install help

# Default target
help:
	@echo "Available targets:"
	@echo "  install      - Install production dependencies"
	@echo "  dev-install  - Install development dependencies"
	@echo "  test         - Run tests with coverage"
	@echo "  test-fast    - Run tests without coverage"
	@echo "  lint         - Run linting (ruff)"
	@echo "  format       - Format code (black + ruff)"
	@echo "  type-check   - Run type checking (mypy)"
	@echo "  quality      - Run all quality checks (lint + type-check)"
	@echo "  clean        - Clean up generated files"
	@echo "  ci           - Run full CI pipeline (quality + test)"

# Installation
install:
	poetry install --only=main

dev-install:
	poetry install
	poetry run pre-commit install

# Testing
test:
	poetry run pytest

test-fast:
	poetry run pytest --no-cov -x

test-watch:
	poetry run pytest-watch

# Code quality
lint:
	poetry run ruff check .

lint-fix:
	poetry run ruff check --fix .

format:
	poetry run black .
	poetry run ruff check --fix .

type-check:
	poetry run mypy llmprogram

quality: lint type-check

# CI pipeline
ci: quality test

# Development
clean:
	find . -type d -name "__pycache__" -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete
	find . -type f -name "*.pyo" -delete
	find . -type f -name "*.pyd" -delete
	find . -type f -name ".coverage" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} +
	find . -type d -name ".pytest_cache" -exec rm -rf {} +
	find . -type d -name ".mypy_cache" -exec rm -rf {} +
	find . -type d -name ".ruff_cache" -exec rm -rf {} +
	find . -type d -name "htmlcov" -exec rm -rf {} +

# Run development server
dev-server:
	poetry run llmprogram-web --reload

# Generate example programs
examples:
	poetry run llmprogram generate-yaml "Create a program that translates text between languages" \
		--example-input "Hello, how are you?" \
		--example-output '{"translated_text": "Hola, ¿cómo estás?", "source_language": "English", "target_language": "Spanish"}' \
		--output examples/translator.yaml

# Check dependencies for security issues
security:
	poetry run safety check

# Update dependencies
update:
	poetry update

# Run pre-commit on all files
pre-commit:
	poetry run pre-commit run --all-files