

import argparse
import sqlite3
import json
import yaml
import asyncio
import sys
from pathlib import Path

# Add the parent directory to sys.path to import LLMProgram
sys.path.append(str(Path(__file__).parent.parent))

from llmprogram.LLMProgram import LLMProgram

def generate_dataset(db_path, output_path):
    """Generates a dataset for LLM fine-tuning from a SQLite database."""
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    cursor.execute("SELECT llm_input, llm_output FROM program_logs")
    rows = cursor.fetchall()
    conn.close()

    with open(output_path, 'w') as f:
        for row in rows:
            llm_input, llm_output = row
            # The llm_input is a combination of the system prompt and the user prompt.
            # We can use this as the "instruction" for fine-tuning.
            instruction = llm_input
            output = llm_output

            dataset_entry = {
                "instruction": instruction,
                "output": output
            }
            f.write(json.dumps(dataset_entry) + '\n')

def load_inputs(input_path):
    """Load inputs from a JSON or YAML file."""
    with open(input_path, 'r') as f:
        if input_path.endswith('.yaml') or input_path.endswith('.yml'):
            return yaml.safe_load(f)
        else:
            return json.load(f)

async def run_program(program_path, inputs, output_path=None, stream=False):
    """Run an LLM program with the given inputs."""
    try:
        # Load inputs from file if provided
        if isinstance(inputs, str):
            inputs = load_inputs(inputs)
        
        # If inputs is a list, run in batch mode
        if isinstance(inputs, list):
            print(f"Running batch processing with {len(inputs)} inputs...")
            async with LLMProgram(program_path) as program:
                results = await program.batch_process(inputs)
        else:
            # Run in single mode
            async with LLMProgram(program_path) as program:
                if stream:
                    print("Streaming response:")
                    results = []
                    async for chunk in program.stream(**inputs):
                        if chunk['type'] == 'content':
                            print(json.dumps(chunk['data'], indent=2))
                            results.append(chunk['data'])
                        elif chunk['type'] == 'tool_result':
                            print(f"Tool '{chunk['tool_name']}' result: {chunk['result']}")
                        elif chunk['type'] == 'tool_error':
                            print(f"Tool '{chunk['tool_name']}' error: {chunk['error']}")
                else:
                    results = await program(**inputs)
        
        # Output results
        if output_path:
            with open(output_path, 'w') as f:
                json.dump(results, f, indent=2)
            print(f"Results saved to {output_path}")
        else:
            if not stream:
                print(json.dumps(results, indent=2))
                
    except Exception as e:
        print(f"Error running program: {str(e)}", file=sys.stderr)
        sys.exit(1)

def main():
    parser = argparse.ArgumentParser(description='LLM Program CLI')
    subparsers = parser.add_subparsers(dest='command')

    # generate-dataset command
    parser_generate_dataset = subparsers.add_parser('generate-dataset', help='Generate an instruction dataset for LLM fine-tuning.')
    parser_generate_dataset.add_argument('database_path', help='The path to the SQLite database file.')
    parser_generate_dataset.add_argument('output_path', help='The path to write the generated dataset to.')

    # run command
    parser_run = subparsers.add_parser('run', help='Run an LLM program with inputs.')
    parser_run.add_argument('program_path', help='The path to the program YAML file.')
    parser_run.add_argument('--inputs', '-i', help='Path to JSON/YAML file containing inputs.')
    parser_run.add_argument('--output', '-o', help='Path to output file (default: stdout).')
    parser_run.add_argument('--stream', '-s', action='store_true', help='Stream the response.')
    parser_run.add_argument('--input-json', help='JSON string of inputs.')

    args = parser.parse_args()

    if args.command == 'generate-dataset':
        generate_dataset(args.database_path, args.output_path)
    elif args.command == 'run':
        # Handle inputs
        inputs = {}
        if args.input_json:
            inputs = json.loads(args.input_json)
        elif args.inputs:
            inputs = args.inputs  # Will be loaded in run_program
        else:
            # Try to read from stdin if no input file is provided
            if not sys.stdin.isatty():
                inputs = json.load(sys.stdin)
        
        # Run the program
        asyncio.run(run_program(args.program_path, inputs, args.output, args.stream))
    else:
        parser.print_help()

if __name__ == '__main__':
    main()

