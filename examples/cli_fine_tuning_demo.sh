#!/bin/bash

# LLMProgram Multi-Provider Fine-tuning CLI Demo
# This script demonstrates the CLI usage for fine-tuning across different providers

echo "🌟 LLMProgram Multi-Provider Fine-tuning CLI Demo"
echo "=================================================="

# Check if required environment variables are set
if [ -z "$OPENAI_API_KEY" ]; then
    echo "⚠️  Warning: OPENAI_API_KEY not set"
fi

if [ -z "$TOGETHER_API_KEY" ]; then
    echo "⚠️  Warning: TOGETHER_API_KEY not set"
fi

echo ""
echo "📊 Dataset Validation Example"
echo "-----------------------------"

# Validate a dataset (if it exists)
if [ -f "examples/datasets/sentiment_training.jsonl" ]; then
    echo "Validating sentiment training dataset..."
    llmprogram validate-dataset examples/datasets/sentiment_training.jsonl
else
    echo "⚠️  Sample dataset not found. Run the Python example first to create sample datasets."
fi

echo ""
echo "🚀 Fine-tuning Examples"
echo "----------------------"

# Example 1: OpenAI GPT-4o mini with supervised fine-tuning
echo ""
echo "1. OpenAI GPT-4o mini (Supervised Fine-tuning)"
echo "   Command: llmprogram finetune start program.db --provider openai --method supervised_fine_tuning --model gpt-4o-mini"
echo "   Note: This would start a real fine-tuning job if program.db exists and API key is set"

# Example 2: Together.ai Llama with LoRA
echo ""
echo "2. Together.ai Llama 3.1 (LoRA Fine-tuning)"
echo "   Command: llmprogram finetune start program.db --provider together --method lora --model meta-llama/Llama-3.1-8B"
echo "   Note: Efficient parameter training with LoRA"

# Example 3: OpenAI with DPO
echo ""
echo "3. OpenAI GPT-4o mini (Direct Preference Optimization)"
echo "   Command: llmprogram finetune start program.db --provider openai --method direct_preference_optimization --model gpt-4o-mini --learning-rate 0.00005"
echo "   Note: Advanced alignment technique for better human preference matching"

# Example 4: Cohere classification
echo ""
echo "4. Cohere Classification Fine-tuning"
echo "   Command: llmprogram finetune start program.db --provider cohere --method supervised_fine_tuning --model command"
echo "   Note: Great for text classification tasks"

echo ""
echo "📈 Job Management Examples"
echo "------------------------"

echo ""
echo "Check job status:"
echo "llmprogram finetune status ftjob-abc123 --provider openai"

echo ""
echo "List recent jobs:"
echo "llmprogram finetune list --provider openai"
echo "llmprogram finetune list --provider together"

echo ""
echo "Cancel a job:"
echo "llmprogram finetune cancel ftjob-abc123 --provider openai"

echo ""
echo "🔧 Advanced Examples"
echo "-------------------"

echo ""
echo "Custom hyperparameters:"
echo "llmprogram finetune start program.db \\"
echo "  --provider openai \\"
echo "  --method supervised_fine_tuning \\"
echo "  --model gpt-4o-mini \\"
echo "  --n-epochs 5 \\"
echo "  --batch-size 16 \\"
echo "  --learning-rate 0.0002 \\"
echo "  --max-examples 1000 \\"
echo "  --system-prompt 'You are a specialized assistant.' \\"
echo "  --suffix my-custom-model"

echo ""
echo "Background training (don't wait for completion):"
echo "llmprogram finetune start program.db --provider together --method lora --no-wait"

echo ""
echo "🌐 Multi-Provider Comparison"
echo "---------------------------"

echo ""
echo "Provider capabilities and when to use each:"
echo ""
echo "OpenAI:"
echo "  ✅ High quality models (GPT-4o mini)"
echo "  ✅ Advanced methods (DPO, RFT)"
echo "  ✅ Vision fine-tuning"
echo "  💰 Higher cost"
echo "  📊 Min 10 examples"
echo ""
echo "Together.ai:"
echo "  ✅ Long context (32K tokens)"
echo "  ✅ LoRA efficiency"
echo "  ✅ Open source models (Llama)"
echo "  💰 Good cost balance"
echo "  📊 Min 5 examples"
echo ""
echo "Cohere:"
echo "  ✅ Great for classification"
echo "  ✅ Multiple languages"
echo "  ✅ Fast training"
echo "  💰 Competitive pricing"
echo "  📊 Min 2 examples"
echo ""
echo "Replicate:"
echo "  ✅ Very fast (2 minutes)"
echo "  ✅ Very cheap (<$2)"
echo "  ✅ Image models (FLUX, Stable Diffusion)"
echo "  ⚡ LoRA only"

echo ""
echo "💡 Next Steps"
echo "------------"

echo ""
echo "1. Set up your API keys:"
echo "   export OPENAI_API_KEY='sk-...'"
echo "   export TOGETHER_API_KEY='...'"
echo "   export COHERE_API_KEY='...'"
echo ""
echo "2. Generate a dataset from your program logs:"
echo "   # Run your LLM program to generate logs first"
echo "   python -c \"from llmprogram import LLMProgram; import asyncio; asyncio.run(LLMProgram('program.yaml')(text='test'))\""
echo ""
echo "3. Start fine-tuning:"
echo "   llmprogram finetune start program.db --provider openai"
echo ""
echo "4. Monitor progress:"
echo "   llmprogram finetune status <job-id> --provider openai"
echo ""
echo "5. Use your fine-tuned model:"
echo "   # Update your program.yaml to use the fine-tuned model ID"
echo ""

echo "🎉 Demo completed! Check the documentation for more details."