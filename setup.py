
from setuptools import setup, find_packages

setup(
    name='llmprogram',
    version='0.1.0',
    packages=find_packages(),
    install_requires=[
        'pyyaml',
        'openai',
        'jinja2',
        'jsonschema',
        'redis',
        'aiosqlite',
    ],
    author='Dipankar Sarkar',
    author_email='dipankarsarkar@example.com',
    description='A Python package for creating and running LLM programs.',
    long_description=open('README.md').read(),
    long_description_content_type='text/markdown',
    url='https://github.com/dipankarsarkar/llmprogram',
    classifiers=[
        'Programming Language :: Python :: 3',
        'License :: OSI Approved :: MIT License',
        'Operating System :: OS Independent',
    ],
    python_requires='>=3.6',
    entry_points={
        'console_scripts': [
            'llmprogram=llmprogram.cli:main',
        ],
    },
)
