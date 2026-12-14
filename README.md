# LinMint WSL

![LinMint logo](assets/linmint-logo.svg)

**Fresh. Open. Stable.** — Ubuntu-powered developer environment inside Windows Subsystem for Linux 2.

> LinMint WSL does not replace Windows. It installs development tools inside an Ubuntu WSL distribution. LinMint Desktop is a separate bootable Linux OS project.

## Included developer tools
- Python 3, pip and venv: python, python3, pip
- OpenJDK 17: java, javac
- C and C++ compiler toolchain: gcc, g++, make, cmake
- Node.js and npm: node, npm
- Git, curl, wget, zip/unzip and nano

The installer uses Ubuntu APT repositories. Exact package versions depend on the Ubuntu release and enabled repositories. Node.js is installed from the Ubuntu repository; this prioritizes a simple setup over always having the newest Node release.

## Requirements
- 64-bit Windows 10 build 19041+ or Windows 11.
- CPU virtualization enabled; WSL 2 supported by the Windows edition.
- Internet access and administrator rights for initial WSL setup.
- 4 GB RAM: suitable for basic development; large builds and local AI models may be slow.

## Install
1. Enable WSL 2 and install Ubuntu. From Windows CMD or PowerShell, use: wsl --install -d Ubuntu
2. Open Ubuntu from the Start menu and finish its first-run username/password setup.
3. In the Ubuntu terminal, run:

```bash
sudo apt update
sudo apt install -y curl ca-certificates
curl -fsSL https://raw.githubusercontent.com/KenzRewa/LinMint/main/scripts/install-linmint.sh | bash
```

4. Verify the tools:

```bash
python --version
pip --version
java -version
javac -version
gcc --version
g++ --version
node --version
npm --version
```

No custom linmint command is required. Use the normal Linux and language-tool commands directly.

## Optional local AI
Ollama can be installed separately, but local model downloads use substantial disk space and RAM. On a 4 GB computer, start with a very small quantized model and expect limited performance. Do not expose Ollama's local API port publicly without authentication and network controls.

## Windows installer source
The Inno Setup and PowerShell files help enable WSL and prepare the Windows side. The EXE build must complete successfully in GitHub Actions before a downloadable installer is available. The current Windows helper does not silently install Ubuntu or Linux development packages; complete Ubuntu first-run setup and run the command above.

## Safety and scope
- LinMint WSL does not repartition disks, change the Windows bootloader, or replace Windows.
- Package installation requires internet access and uses sudo inside Ubuntu.
- Review scripts before piping remote content into Bash.
- This is an early development build, not a signed production installer.
