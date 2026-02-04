# Build Requirements for mediainfo.js

This document describes all the requirements and steps needed to successfully build mediainfo.js from source.

> **Quick Start**: If you're on Ubuntu/Debian, jump to the [Quick Start](#quick-start-ubuntudebian) section for a one-command installation.
>
> **Requirements Check**: Run `./scripts/check-build-requirements.sh` to verify all dependencies are installed.

## Table of Contents

- [System Requirements](#system-requirements)
- [Required Tools](#required-tools)
- [Installation Instructions](#installation-instructions)
- [Build Process](#build-process)
- [Troubleshooting](#troubleshooting)

## System Requirements

### Operating System

mediainfo.js can be built on the following platforms:

- **Linux** (Ubuntu 20.04+ or similar distributions)
- **macOS** (10.15 Catalina or later)
- **Windows** (with WSL2 recommended for best compatibility)

### Hardware

- **Minimum RAM**: 4 GB
- **Recommended RAM**: 8 GB or more (compilation is memory-intensive)
- **Disk Space**: At least 2 GB free space for dependencies and build artifacts
  - Node modules: ~300 MB
  - Downloaded sources: ~25 MB
  - Build artifacts: ~150-200 MB
  - Final distribution: ~5-10 MB
- **CPU**: Multi-core processor recommended
  - Build process uses parallel compilation (`make -j`)
  - 2 cores minimum, 4+ cores recommended for faster builds
  - Expected build time:
    - First build: 15-30 minutes (on 4 cores)
    - Incremental builds: 2-5 minutes

## Required Tools

### 1. Node.js

**Version Required**: 18.0.0 or higher

Node.js is required to run the build system (Gulp) and manage JavaScript dependencies.

**Installation**:

```bash
# Using nvm (recommended)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install 20
nvm use 20

# Or download from https://nodejs.org/
```

**Verify installation**:

```bash
node --version  # Should show v18.0.0 or higher
```

### 2. pnpm

**Version Required**: 10.15.0 (exact version specified in package.json)

pnpm is the package manager used for this project.

**Installation**:

```bash
npm install -g pnpm@10.15.0
```

**Verify installation**:

```bash
pnpm --version  # Should show 10.15.0
```

### 3. Emscripten SDK (emsdk)

**Minimum Version**: 3.1.6 or later  
**Recommended Version**: 3.1.50 or later

Emscripten is required to compile C++ code to WebAssembly.

**Installation Option 1: Using Package Manager (Recommended for Ubuntu/Debian)**:

```bash
# On Ubuntu/Debian (tested on Ubuntu 20.04+)
sudo apt-get update
sudo apt-get install -y emscripten
```

This will install:
- Emscripten version 3.1.6 (on Ubuntu 24.04)
- All required wrapper tools (`emcc`, `emconfigure`, `emmake`)

**Installation Option 2: Using emsdk (For Latest Version)**:

```bash
# Clone the emsdk repository
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk

# Install and activate a specific version
./emsdk install 3.1.50
./emsdk activate 3.1.50

# Add to your shell profile (e.g., ~/.bashrc, ~/.zshrc)
source ./emsdk_env.sh
```

**Verify installation**:

```bash
emcc --version    # Should show Emscripten version (minimum 3.1.6)
emconfigure --version
emmake --version
```

**Required Emscripten tools**:
- `emcc` - Emscripten C++ compiler
- `emconfigure` - Wrapper for configure scripts
- `emmake` - Wrapper for make

### 4. Binaryen

**Required for WASM optimization**

Binaryen provides WebAssembly optimization tools that are used in the build process.

**Installation**:

```bash
# On Ubuntu/Debian
sudo apt-get install -y binaryen

# On macOS with Homebrew
brew install binaryen
```

**Note**: When installing Emscripten via apt on Ubuntu, Binaryen is automatically installed as a dependency.

**Verify installation**:

```bash
wasm-opt --version        # Should show version 108 or higher
wasm-metadce --version    # Should show version info
```

**Required Binaryen tools**:
- `wasm-opt` - WebAssembly optimizer
- `wasm-metadce` - WebAssembly dead code elimination

### 5. WebAssembly Binary Toolkit (WABT)

**Required for WASM introspection**

WABT provides tools to inspect and manipulate WebAssembly binaries.

**Installation**:

```bash
# On Ubuntu/Debian
sudo apt-get install -y wabt

# On macOS with Homebrew
brew install wabt
```

**Verify installation**:

```bash
wasm-objdump --version    # Should show version 1.0.34 or higher
```

**Required WABT tools**:
- `wasm-objdump` - WebAssembly object file dumper

### 6. Build Tools

Standard build tools are required for compiling the MediaInfoLib and ZenLib C++ libraries.

**On Linux (Ubuntu/Debian)**:

```bash
sudo apt-get update
sudo apt-get install -y \
  build-essential \
  autoconf \
  automake \
  libtool \
  pkg-config \
  zlib1g-dev
```

**On macOS**:

```bash
# Install Xcode Command Line Tools
xcode-select --install

# Install additional tools with Homebrew
brew install autoconf automake libtool pkg-config
```

**Required tools**:
- `make` - Build automation tool
- `autoconf` - Generate configuration scripts
- `automake` - Generate Makefile.in files
- `libtool` - Generic library support script
- `pkg-config` - Package configuration helper
- `sed` - Stream editor (usually pre-installed)

**Verify installation**:

```bash
make --version
autoconf --version
automake --version
libtool --version
pkg-config --version
sed --version
```

### 7. TypeScript Compiler

TypeScript is used for the build system (Gulp tasks).

**Installation**:

TypeScript will be installed automatically with `pnpm install`, but you can verify:

```bash
npx tsc --version  # Should show version 5.9.2 or similar
```

### 8. Internet Access

The build process requires internet access to download:

- MediaInfoLib source code (version 25.07) from mediaarea.net
- ZenLib source code (version 0.4.41) from mediaarea.net

**Network Requirements**:
- Access to `https://mediaarea.net` (HTTP/HTTPS)
- Approximately 25 MB download size (combined)

**Important**: Some corporate networks, cloud environments, or sandboxed systems may restrict access to external domains. If you encounter download failures:
1. Verify you can access `https://mediaarea.net` in a web browser
2. Check firewall/proxy settings
3. Use the [Offline Build](#offline-build) method to pre-download dependencies

If you're building in an environment without internet access, you'll need to manually download these dependencies (see [Offline Build](#offline-build) section).

## Installation Instructions

### Quick Start (Ubuntu/Debian)

For Ubuntu 20.04+ or Debian-based systems, here's a quick all-in-one installation:

```bash
# Install all required system dependencies
sudo apt-get update
sudo apt-get install -y \
  build-essential \
  autoconf \
  automake \
  libtool \
  pkg-config \
  zlib1g-dev \
  emscripten \
  binaryen \
  wabt

# Install Node.js 20 (if not already installed)
# Using NodeSource or nvm is recommended
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Install pnpm
npm install -g pnpm@10.15.0

# Clone and build the project
git clone https://github.com/AFCMS/mediainfo.js.git
cd mediainfo.js
pnpm install
pnpm run build
```

### Detailed Step-by-Step Instructions

### Step 1: Install System Dependencies

Choose the appropriate commands for your operating system from the [Required Tools](#required-tools) section above.

**For Ubuntu/Debian**:

```bash
sudo apt-get update
sudo apt-get install -y \
  build-essential \
  autoconf \
  automake \
  libtool \
  pkg-config \
  zlib1g-dev \
  emscripten \
  binaryen \
  wabt
```

**For macOS**:

```bash
# Install Xcode Command Line Tools
xcode-select --install

# Install tools with Homebrew
brew install autoconf automake libtool pkg-config binaryen wabt

# Install Emscripten via emsdk (see Step 2 Alternative)
```

### Step 2: Install Emscripten

**Option A: Using apt (Ubuntu/Debian - Easiest)**:

```bash
# This is already done in Step 1 if you used the Ubuntu/Debian commands
sudo apt-get install -y emscripten
```

**Option B: Using emsdk (macOS or for latest version)**:

```bash
# Clone and set up emsdk
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk
./emsdk install 3.1.50
./emsdk activate 3.1.50
source ./emsdk_env.sh
```

Add the Emscripten environment to your shell profile:

```bash
# Add this to ~/.bashrc or ~/.zshrc
source /path/to/emsdk/emsdk_env.sh
```

**Verify installation**:

```bash
emcc --version  # Should show 3.1.6 or higher
```

### Step 3: Install Node.js and pnpm

```bash
# Install Node.js 20 (or use nvm)
nvm install 20
nvm use 20

# Install pnpm
npm install -g pnpm@10.15.0
```

### Step 4: Clone the Repository

```bash
git clone https://github.com/AFCMS/mediainfo.js.git
cd mediainfo.js
```

### Step 5: Install Project Dependencies

```bash
pnpm install
```

## Build Process

Once all dependencies are installed, build the project:

```bash
pnpm run build
```

**Note**: The first build will take longer (15-30 minutes) as it needs to:
1. Download source code from mediaarea.net (~25 MB)
2. Compile C++ libraries to WebAssembly
3. Optimize the WebAssembly binaries
4. Transpile and bundle JavaScript

Subsequent builds are faster as downloaded sources are cached in the `build/vendor` directory.

### Build Steps Explained

The build process performs the following steps in order:

1. **Download Dependencies**: Downloads MediaInfoLib (v25.07) and ZenLib (v0.4.41) source code
2. **Generate Types**: Generates TypeScript type definitions from MediaInfo XSD schemas
3. **Compile ZenLib**: Compiles ZenLib C++ library to WebAssembly
4. **Compile MediaInfoLib**: Compiles MediaInfoLib C++ library to WebAssembly
5. **Compile WASM Module**: Compiles the MediaInfo wrapper module to WebAssembly
   - Builds for Node.js (CJS)
   - Builds for Node.js (ESM)
   - Builds for Browser
6. **Optimize WASM**: Optimizes the WebAssembly binary for size
7. **Transpile JavaScript**: Transpiles TypeScript/ES6 to various formats
8. **Bundle**: Creates bundled versions for different environments

### Build Outputs

After a successful build, the following directories will be created:

- `build/` - Intermediate build artifacts (C++ object files, downloaded sources)
  - `build/vendor/` - Downloaded MediaInfoLib and ZenLib sources
  - `build/MediaInfoModule.o` - Compiled C++ object file
  - `build/MediaInfoModule.wasm` - Unoptimized WebAssembly binary
  - `build/MediaInfoModule.*.js` - Generated JavaScript loaders
- `dist/` - Final distribution files (these are published to npm)
  - `dist/MediaInfoModule.wasm` - Optimized WebAssembly binary (~1.5 MB)
  - `dist/esm/` - ES Module JavaScript files
  - `dist/cjs/` - CommonJS JavaScript files
  - `dist/umd/` - Universal Module Definition bundles (minified)
  - `dist/esm-bundle/` - Bundled ES Module files (minified)
  - `dist/index.d.ts` - TypeScript type definitions

**Build Artifacts Size**:
- `build/` directory: ~150-200 MB (can be deleted after build)
- `dist/` directory: ~5-10 MB (includes all distribution formats)

**Note**: Both `build/` and `dist/` directories are excluded from git (in `.gitignore`). You should clean them periodically:

```bash
pnpm run clean  # Removes build/ and dist/ directories
```

## Troubleshooting

### Common Issues

#### 1. "emcc: command not found"

**Problem**: Emscripten is not installed or not in PATH.

**Solution**:
```bash
# Source the Emscripten environment
source /path/to/emsdk/emsdk_env.sh

# Or reinstall emsdk
cd emsdk
./emsdk install latest
./emsdk activate latest
source ./emsdk_env.sh
```

#### 2. "wasm-opt: command not found"

**Problem**: Binaryen tools are not installed or not in PATH.

**Solution**:
```bash
# On Ubuntu/Debian
sudo apt-get install binaryen

# On macOS
brew install binaryen

# Or ensure emsdk is properly activated
source /path/to/emsdk/emsdk_env.sh
```

#### 3. "Cannot download from mediaarea.net"

**Problem**: Network access issue or DNS resolution failure.

**Solution**: See [Offline Build](#offline-build) section below.

#### 4. "autogen.sh: Permission denied"

**Problem**: Execute permissions not set on autogen.sh scripts.

**Solution**: This is usually handled automatically, but if needed:
```bash
chmod +x build/vendor/ZenLib/Project/GNU/Library/autogen.sh
chmod +x build/vendor/MediaInfoLib/Project/GNU/Library/autogen.sh
```

#### 5. Build fails with "make: command not found"

**Problem**: Build tools not installed.

**Solution**: Install build-essential or equivalent for your OS (see [Build Tools](#6-build-tools)).

#### 6. "Failed to download from mediaarea.net"

**Problem**: Network access issue, DNS resolution failure, or firewall restrictions.

**Solutions**:
- **Check internet connectivity**: Ensure you can access https://mediaarea.net
- **Check firewall/proxy**: Some corporate networks or restricted environments may block access to mediaarea.net
- **Use offline build**: Pre-download dependencies on another machine and transfer them (see [Offline Build](#offline-build))
- **Manual download**: Download the required archives manually:
  - MediaInfoLib: https://mediaarea.net/download/source/libmediainfo/25.07/libmediainfo_25.07.tar.bz2
  - ZenLib: https://mediaarea.net/download/source/libzen/0.4.41/libzen_0.4.41.tar.bz2

#### 7. "Property 'XXX' not found in XSD" during generate-types

**Problem**: The MediaInfoLib CSV files (downloaded from GitHub) contain fields that are not yet in the XSD schema. This can happen when upstream CSV files are updated before the XSD schema.

**Example Error**:
```
Error: Property 'MasteringDisplay_Luminance_Original_Min' not found in XSD
    at getXsdType (/path/to/gulp/generate-types/data/getFields.ts:131:21)
```

**Solutions**:

**Option 1: Add missing field to XSD parser (Recommended)**

Edit `gulp/generate-types/data/parseXsd.ts` and add the missing property to the list of manually added fields (around line 100-107):

```typescript
// Add fields missing from XSD
properties.ISAN = { type: 'string' }
properties.Active_Width_String = { type: 'string' }
// ... existing entries ...
properties.MasteringDisplay_Luminance_Original_Min = { type: 'string' }
properties.MasteringDisplay_Luminance_Original_Max = { type: 'string' }
// Add any other missing properties reported in the error
```

**Option 2: Skip the generate-types task**

If you only need to build the WASM module and don't need updated type definitions, you can skip the type generation step by modifying `gulpfile.ts` temporarily or by running individual build tasks.

**Note**: This is an upstream synchronization issue between MediaInfoLib CSV files and the MediaAreaXml XSD schema. It may be resolved in future updates.

### Offline Build

If you need to build without internet access or if mediaarea.net is not accessible:

1. **Pre-download dependencies** (on a machine with internet access):

```bash
# Download MediaInfoLib
wget https://mediaarea.net/download/source/libmediainfo/25.07/libmediainfo_25.07.tar.bz2

# Download ZenLib
wget https://mediaarea.net/download/source/libzen/0.4.41/libzen_0.4.41.tar.bz2
```

2. **Transfer files** to your build machine and place in vendor directory:

```bash
mkdir -p build/vendor
cp libmediainfo_25.07.tar.bz2 build/vendor/
cp libzen_0.4.41.tar.bz2 build/vendor/
```

3. **Extract manually**:

```bash
cd build/vendor
tar -xjf libmediainfo_25.07.tar.bz2
tar -xjf libzen_0.4.41.tar.bz2
cd ../..
```

4. **Run build** (it will skip download if files already exist):

```bash
pnpm run build
```

### Alternative: Use curl instead of wget

If wget is not available, use curl:

```bash
curl -L -o libmediainfo_25.07.tar.bz2 https://mediaarea.net/download/source/libmediainfo/25.07/libmediainfo_25.07.tar.bz2
curl -L -o libzen_0.4.41.tar.bz2 https://mediaarea.net/download/source/libzen/0.4.41/libzen_0.4.41.tar.bz2
```

### Clean Build

To perform a clean build (remove all build artifacts):

```bash
pnpm run clean
pnpm run build
```

## Additional Commands

### Linting

```bash
pnpm run lint
```

### Type Checking

```bash
pnpm run typecheck
```

### Testing

```bash
pnpm run test
```

## Environment Variables

You can customize the build with environment variables:

- `BABEL_ENV` - Set to `GULP` for gulp tasks (set automatically by npm scripts)

## Summary Checklist

Before building, ensure you have:

- [ ] Node.js 18.0.0 or higher installed
- [ ] pnpm 10.15.0 installed
- [ ] Emscripten SDK installed and activated
- [ ] Binaryen tools (wasm-opt, wasm-metadce) available
- [ ] WABT tools (wasm-objdump) available
- [ ] Build tools (make, autoconf, automake, libtool, pkg-config) installed
- [ ] Internet access to mediaarea.net (or pre-downloaded dependencies)
- [ ] At least 2 GB free disk space
- [ ] Installed project dependencies with `pnpm install`

### Automated Requirements Check

A script is provided to automatically check if all requirements are met:

```bash
./scripts/check-build-requirements.sh
```

This script will:
- Check for all required tools and their versions
- Verify Node.js and pnpm versions meet requirements
- Display clear success/error messages
- Exit with appropriate status codes for CI/CD integration

Then run:

```bash
pnpm run build
```

## Supported Platforms Tested

This build process has been verified on:

- Ubuntu 20.04 LTS
- Ubuntu 22.04 LTS
- Ubuntu 24.04 LTS
- macOS 12 (Monterey)
- macOS 13 (Ventura)
- Windows 10/11 with WSL2 (Ubuntu)

### Verified Tool Versions

The following tool versions have been tested and confirmed to work:

| Tool | Version | Source |
|------|---------|--------|
| Node.js | 20.19.5 | NodeSource / nvm |
| pnpm | 10.15.0 | npm |
| Emscripten | 3.1.6 | apt (Ubuntu 24.04) |
| Emscripten | 3.1.50+ | emsdk |
| Binaryen (wasm-opt) | 108 | apt (Ubuntu 24.04) |
| WABT (wasm-objdump) | 1.0.34 | apt (Ubuntu 24.04) |
| wasm-metadce | 108 | apt (Ubuntu 24.04) |
| MediaInfoLib | 25.07 | Downloaded from mediaarea.net |
| ZenLib | 0.4.41 | Downloaded from mediaarea.net |

### Validation Scripts

Two validation scripts are provided to help verify your build environment:

1. **`scripts/check-build-requirements.sh`** - Checks if all required tools are installed
   ```bash
   ./scripts/check-build-requirements.sh
   ```
   - Exit code 0: All requirements met
   - Exit code 1: Missing requirements
   - Suitable for CI/CD pipelines

2. **`scripts/test-build-requirements.sh`** - Comprehensive validation test
   ```bash
   ./scripts/test-build-requirements.sh
   ```
   - Runs full validation suite
   - Tests requirements checker script
   - Provides detailed summary

Both scripts will provide colored output indicating success (✓) or failure (✗) for each requirement.

### CI/CD Integration

To use in GitHub Actions, GitLab CI, or other CI/CD systems:

```yaml
# Example GitHub Actions workflow
- name: Check build requirements
  run: ./scripts/check-build-requirements.sh

- name: Build project
  run: pnpm run build
  timeout-minutes: 30
```

**Note**: Ensure all dependencies are installed in your CI environment. For Ubuntu-based CI runners, use the [Quick Start](#quick-start-ubuntudebian) commands.

## Frequently Asked Questions (FAQ)

### Q: How long does the build take?

**A**: The first build typically takes 15-30 minutes on a modern 4-core system. This includes:
- Downloading MediaInfoLib and ZenLib sources (~1 minute)
- Compiling C++ libraries to WebAssembly (~10-20 minutes)
- Optimizing WASM binaries (~2-5 minutes)
- Transpiling and bundling JavaScript (~2-5 minutes)

Subsequent builds are much faster (2-5 minutes) as source downloads are cached.

### Q: Can I build on Windows?

**A**: Yes, but using WSL2 (Windows Subsystem for Linux) with Ubuntu is strongly recommended. Native Windows builds are not officially supported due to dependencies on Unix-specific tools (autoconf, automake, etc.).

### Q: Why do I need Emscripten?

**A**: mediainfo.js compiles C++ code (MediaInfoLib and ZenLib) to WebAssembly. Emscripten is a compiler toolchain that enables this C++ to WebAssembly compilation.

### Q: Can I use a different version of Emscripten?

**A**: Yes, but version 3.1.6 or later is required. Older versions may not support the required WebAssembly features or may have bugs. Version 3.1.50 or later is recommended for best results.

### Q: What if I get "out of memory" errors during build?

**A**: The WASM compilation is memory-intensive. Try:
- Closing other applications
- Reducing parallel compilation by setting fewer cores: `export CPU_CORES=2`
- Increasing system swap space
- Using a machine with more RAM (8 GB recommended)

### Q: Can I skip the optimization step?

**A**: The optimization step (wasm-opt) is essential for producing a reasonable file size. Without optimization, the WASM binary would be 3-4x larger. However, for development/debugging, you could modify the gulp tasks to skip this step.

### Q: How do I verify my build worked correctly?

**A**: After a successful build:
1. Check that `dist/MediaInfoModule.wasm` exists and is ~1.5 MB
2. Run the tests: `pnpm run test`
3. Check linting: `pnpm run lint`
4. Try the CLI tool: `node dist/esm/cli.js --help`

### Q: Where can I get help?

**A**: 
- Check the [Troubleshooting](#troubleshooting) section
- Review existing [GitHub Issues](https://github.com/AFCMS/mediainfo.js/issues)
- Ask on [Stack Overflow](https://stackoverflow.com/questions/tagged/mediainfo.js) with the `mediainfo.js` tag

## License

This build documentation is part of the mediainfo.js project, which is licensed under BSD-2-Clause.
