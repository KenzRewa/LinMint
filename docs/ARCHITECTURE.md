# LinMint WSL architecture

- Host: Windows 10 build 19041+ / Windows 11, x64.
- Linux runtime: Ubuntu under WSL 2.
- Shell: Bash; the LinMint CLI is a small Bash command installed in ~/.local/bin.
- Local AI: optional Ollama service inside the Linux environment; localhost API defaults to port 11434.
- Cloud AI: provider-neutral environment variables; no credentials stored in source.
- Windows setup: Inno Setup EXE enables Windows optional features and provides next-step instructions. Ubuntu distribution installation and first-run user creation are completed through WSL.

## Security notes
- No API key is embedded in the project.
- No public network binding is configured for Ollama.
- No Windows disk partitioning or bootloader modification is performed.
- Remote shell installers should be inspected before execution.
