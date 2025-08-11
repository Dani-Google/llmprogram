

import asyncio
from llmprogram import LLMProgram

async def main():
    # Make sure to set your OPENAI_API_KEY environment variable
    program = LLMProgram('examples/email_generator.yaml')
    result = await program(
        to='test@example.com',
        from='test@example.com',
        purpose='A meeting to discuss the new project.'
    )
    print(f"Subject: {result['subject']}")
    print(f"Body:\n{result['body']}")

if __name__ == '__main__':
    asyncio.run(main())

