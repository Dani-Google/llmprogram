# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

`llmprogram` is a Python package for creating and running LLM programs using YAML-based configurations. It focuses on programmatic LLM chains, data validation, automatic dataset generation for fine-tuning, and provides both CLI and web service interfaces.

## Core Architecture

### Main Components

- **`LLMProgram.py`**: Core class that loads YAML configurations, validates inputs/outputs using JSON schemas, handles OpenAI API calls with caching (Redis), logging (SQLite), and supports tools/functions, streaming, and batch processing
- **`cli.py`**: Command-line interface with commands for running programs, generating datasets, analytics, YAML generation, and multi-provider fine-tuning
- **`web.py`**: FastAPI web service that exposes LLM programs as REST endpoints with automatic OpenAPI documentation and analytics endpoints
- **`analytics.py`**: DuckDB-based analytics engine for tracking LLM calls, token usage, program performance, and costs
- **`finetuning.py`**: Multi-provider fine-tuning abstraction supporting OpenAI, Together.ai, Cohere, Hugging Face, and others with unified interface

### Key Design Patterns

- **YAML-driven configuration**: Programs are defined in YAML files with model settings, schemas, and Jinja2 templates
- **Async-first**: All operations use async/await for I/O efficiency
- **Validation-centric**: JSON schema validation for both inputs and outputs ensures data integrity
- **Logging for ML lifecycle**: Every execution is logged to SQLite for debugging and fine-tuning dataset generation
- **Provider abstraction**: Unified interface across different LLM providers and fine-tuning services

### Data Flow

1. YAML program loaded → Input validated against schema → Jinja2 template rendered → OpenAI API call (with caching) → Output validated → Result returned + logged to SQLite + analytics tracked

## Development Commands

### Setup
```bash
make dev-install     # Install dependencies and pre-commit hooks
export OPENAI_API_KEY='your-api-key'
```

### Testing
```bash
make test           # Run tests with coverage
make test-fast      # Run tests without coverage, fail fast
pytest tests/test_specific.py::test_function  # Run single test
```

### Code Quality
```bash
make lint           # Run ruff linting
make format         # Format with black + ruff --fix
make type-check     # Run mypy type checking
make quality        # Run lint + type-check
make ci             # Run quality + test (full CI pipeline)
```

### Development Server
```bash
make dev-server     # Start web service with auto-reload
llmprogram-web --directory examples --reload
```

## Fine-tuning System

The multi-provider fine-tuning system supports 9 providers with different methods (SFT, DPO, RFT, LoRA, etc.):

```bash
# OpenAI fine-tuning
llmprogram finetune start program.db --provider openai --method supervised_fine_tuning

# Together.ai LoRA training
llmprogram finetune start program.db --provider together --method lora --model meta-llama/Llama-3.1-8B

# Monitor jobs
llmprogram finetune status <job-id> --provider openai
```

Key classes:
- `FineTuningManager`: Orchestrates multiple providers
- `BaseFineTuningProvider`: Abstract base for provider implementations
- `OpenAIFineTuningProvider`, `TogetherAIFineTuningProvider`: Concrete implementations
- `DatasetValidator`: Provider-specific dataset validation

## Cache Management

Redis caching is implemented with thread-safe async locks in `LLMProgram.py`:
- Cache keys include model configuration for proper invalidation
- Graceful fallback when Redis is unavailable
- TTL-based expiration with configurable timeouts

## Analytics System

DuckDB-based analytics in `analytics.py` tracks:
- LLM calls with token usage and execution time
- Program usage statistics and success rates
- Cost estimation and cache hit rates
- User tracking for multi-tenant scenarios

## Web Service Architecture

FastAPI service in `web.py`:
- Auto-generates endpoints from YAML programs in directory
- Validates requests/responses using program schemas
- Provides OpenAPI documentation at `/docs`
- Includes analytics endpoints for monitoring
- Supports CORS and rate limiting

## Testing Strategy

- Unit tests for each component with mocking for external services
- Integration tests for end-to-end workflows
- Async test fixtures in `conftest.py`
- 80%+ coverage requirement enforced in CI

## Common Patterns

### Adding New Providers
1. Extend `BaseFineTuningProvider`
2. Implement required async methods (`create_job`, `get_job_status`, etc.)
3. Add provider enum to `FineTuningProvider`
4. Register in CLI commands and manager

### Adding New Analytics
1. Extend SQL queries in `analytics.py`
2. Add corresponding web endpoints in `web.py`
3. Update CLI analytics command if needed

### Program Schema Changes
- Input/output schemas are validated using `jsonschema`
- Template rendering uses Jinja2 with sandbox for security
- Model configuration supports OpenAI-compatible endpoints

## Error Handling

- Custom exceptions: `LLMValidationError`, `FineTuningError`
- Graceful degradation for optional services (Redis, analytics)
- Comprehensive logging for debugging and monitoring
- Provider-specific error mapping in fine-tuning system