# LinMint WSL

![LinMint logo](assets/linmint-logo.svg)

**Fresh. Open. Stable.** — Ubuntu-powered Linux environment inside Windows Subsystem for Linux 2.

> LinMint WSL does not replace Windows. It installs an Ubuntu distribution inside WSL 2. The separate LinMint Desktop project will provide a bootable Linux OS.

## Features
- Ubuntu WSL 2 base; ordinary Linux commands remain available (`apt`, `bash`, `curl`, `ssh`, `python3`, etc.).
- `linmint` management command.
- Optional local AI with Ollama (model downloads are separate).
- OpenAI-compatible cloud AI endpoint support without hard-coding API keys.
- Windows installer source (Inno Setup) and GitHub Actions build workflow.

## Requirements
- 64-bit Windows 10 build 19041+ or Windows 11.
- CPU virtualization enabled; WSL 2 supported by the Windows edition.
- Internet access and administrator rights for initial WSL setup.
- 4 GB RAM: the base distro is suitable; local AI model performance depends heavily on model size and available memory.

## Quick install
1. Download `LinMint-WSL-Setup.exe` from the repository's **Actions → Artifacts** or a GitHub Release after a successful build.
2. Run the installer as Administrator.
3. Open **Ubuntu** from the Start menu and complete its first-run Linux username/password setup.
4. In Ubuntu, run:

```bash
curl -fsSL https://raw.githubusercontent.com/KenzRewa/LinMint/main/scripts/install-linmint.sh | bash
source ~/.bashrc
linmint help
```

You can also run the install script directly from this repository after inspecting it.

## Commands
```bash
linmint help
linmint info
linmint update
linmint doctor
linmint ai status
linmint ai install
linmint ai run <model>
linmint ai cloud
```

## Local AI
Run `linmint ai install` to install Ollama. Then, for example, `ollama pull qwen2.5:0.5b` and `linmint ai run qwen2.5:0.5b`. Model availability and memory use vary; 0.5B/1B quantized models are more realistic on a 4 GB machine than larger models.

Ollama normally exposes its local API at `http://localhost:11434`. Do not expose that port publicly without authentication and network controls.

## Cloud AI
Set environment variables for an OpenAI-compatible provider:
```bash
export LINMINT_AI_BASE_URL="https://your-provider.example/v1"
export LINMINT_AI_API_KEY="your-key"
export LINMINT_AI_MODEL="your-model"
```
Then run `linmint ai cloud "Explain Linux permissions"`. This sends the prompt to the configured compatible provider. Never commit API keys, and check your provider's pricing and privacy policy.

## Build the Windows EXE
The GitHub Actions workflow builds the Inno Setup installer on Windows and uploads the EXE as an artifact. To build locally, install Inno Setup 6 and run:
```powershell
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" installer\LinMint.iss
```

## Safety and scope
- The installer does not repartition disks, alter the Windows bootloader, or replace Windows.
- WSL commands run with the permissions of the Linux user; use `sudo` only when required.
- Review scripts before piping remote content into Bash.
- This is an early development build, not a signed production installer.
