# CommitHelper

AI-powered git commit message generator using Claude (Anthropic API).

Analyzes your staged changes and generates clear, conventional commit messages that match your project's style.

## Setup

1. Install dependencies:
```bash
mix deps.get
```

2. Set your Anthropic API key:
```bash
export ANTHROPIC_API_KEY=your_key_here
```

## Usage

1. Stage your changes:
```bash
git add .
```

2. Generate a commit message:
```bash
mix commit.generate
```

3. The tool will:
   - Analyze your staged diff
   - Look at recent commits to match style
   - Generate a conventional commit message
   - Display the suggested message

4. Use the suggested message:
```bash
git commit -m "your generated message"
```

## Features

- ✅ Analyzes git diffs to understand changes
- ✅ Learns from your recent commit history
- ✅ Supports conventional commit format
- ✅ Provides context-aware messages
- ✅ Works with any Elixir/Phoenix project

## Example

```bash
$ git add lib/my_app/accounts.ex
$ mix commit.generate

🔍 Analyzing staged changes...
✓ Found staged changes
🤖 Asking Claude for commit message...

📝 Suggested commit message:

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
feat: add email validation to user registration

Implement comprehensive email validation with regex pattern
and MX record checking to reduce invalid signups
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💡 To use this message, copy it and run:
   git commit -m "<your message>"
```

