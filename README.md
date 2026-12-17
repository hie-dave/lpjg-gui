# LPJ-GUESS GUI

[![CI](https://github.com/hie-dave/lpjg-gui/actions/workflows/ci.yml/badge.svg)](https://github.com/hie-dave/lpjg-gui/actions/workflows/ci.yml)

This repository contains:

- A GUI for LPJ-GUESS, a Dynamic Global Vegetation Model (DGVM)
- A simulation runner for LPJ-GUESS
- Python bindings to the simulation runner
- R bindings to the simulation runner

## Overview

Everything in this repository is built on top of the simulation runner, which
allows the user to programmatically configure and run LPJ-GUESS simulations. The
user can run a set of instruction files, co-varying several parameters in some
predefined way. Simulations can be executed locally or submitted to a PBS
cluster. The simulation runner is exposed through a command-line interface, the
GUI, and Python and R bindings.

The GUI provides a way to interactively configure and run LPJ-GUESS simulations,
view results, and generate plots. It is built with Gtk4 and libadwaita, and is
cross-platform, running on Windows, MacOS, and Linux.

The Python bindings are a thin wrapper around the simulation runner, and are
published to PyPI.

The R bindings are a thin wrapper around the simulation runner, and are
published to, and installable from, GitHub releases.

## Requirements

- Gtk4
- libadwaita
- .NET 11 SDK
- Working local build of LPJ-Guess (technically optional, but required in order
  to do anything useful)

Note that Gtk4 and libadwaita are not required for using the runner in
standalone mode - they are only required for the GUI. Platform-specific
installation instructions for these two packages are provided below.

### Windows

- Install [MSYS2](https://www.msys2.org/)
- Run `pacman -S mingw-w64-clang-x86_64-libadwaita`

### MacOS

Install dependencies with homebrew:

```bash
brew install dotnet-sdk libadwaita adwaita-icon-theme
```

### Linux

Install the following packages:

- Gtk4
- libadwaita
- .NET 11 SDK

## Build

Prerequisites:

- .NET 11 SDK
- Python 3.11 (if building the Python wheel)
- R (if building the R package)

The solution may be built in an IDE of choice, or using the provided Makefile
or .NET CLI:

```bash
# Clone the repository with submodules
git clone --recurse-submodules git@github.com:hie-dave/lpjg-gui.git

make
# dotnet build src/LpjGuess.sln
```

Unit tests may be run using the provided Makefile or .NET CLI:

```bash
make check
# dotnet test src/LpjGuess.sln
```

## Run

### GUI

The GUI may be run via an IDE of choice, or via the provided Makefile or .NET
CLI:

```bash
make run
# dotnet run --project src/LpjGuess.Frontend
```

The GUI requires no CLI arguments, but some optional arguments may be passed to
control the logging. Run with `--help` to view the available CLI options.

### Simulation Runner

The simulation runner provides a way to run a set of LPJ-Guess instructions
multiple times by varying parameters in the instruction files. Generated
simulations can be run locally, or submitted to PBS for execution.

The simulation runner may be run via the command-line interface or through its
Python and R wrappers. For ordinary interactive CLI use, options are read from
a TOML file:

```bash
dotnet run --project src/LpjGuess.Runner.CLI -- <myconfig.toml>
```

An [example .toml file](example.toml) containing all available options is
present in the repository.

### Python Bindings

The python bindings to the simulation runner tool may be built locally, or
installed from PyPI:

```bash
pip install lpjguess-runner
```

For more detailed information, consult the
[PyPI page](https://pypi.org/project/lpjguess-runner/).

### R Bindings

Tagged R package releases are attached to GitHub releases for Linux x64,
Windows x64, and macOS arm64. **Copy the installation block from the
[latest release page](https://github.com/hie-dave/lpjg-gui/releases/latest) into
R or RStudio.** It detects your platform and installs the package and its R
dependencies directly, with no manual download. The runner is self-contained,
so no .NET installation is required to run it.

Alternatively, the R wrapper may be built from source. This requires the .NET 11
SDK on the build machine.

Build and install it from a source checkout with:

```bash
make stage-r RID=linux-x64  # choose the RID for your target machine
make docs-r
R CMD INSTALL r
```

For installation details, complete examples, local and PBS settings, parameter
grid construction, output policies, callbacks, and asynchronous use, see the
[lpjguessRunner documentation](https://hie-dave.github.io/lpjg-gui/)
or the [R wrapper README](r/README.md).
The site includes the [user guides](https://hie-dave.github.io/lpjg-gui/articles/),
[function reference](https://hie-dave.github.io/lpjg-gui/reference/) and
[R changelog](https://hie-dave.github.io/lpjg-gui/news/).

#### Building and publishing the R documentation

With R, Pandoc and the package dependencies installed, run these commands
from the repository root to build the site locally. The examples use
placeholder paths, so the build does not require LPJ-GUESS or .NET.

```bash
Rscript -e 'install.packages(c("pkgdown", "roxygen2"), repos = "https://cloud.r-project.org")'
make site-r
```

Open `r/docs/index.html` to preview the site. Edit `r/README.md`, the roxygen
comments in `r/R/`, the guides in `r/vignettes/` and `r/NEWS.md` to update
the content. Use a heading such as `# lpjguessRunner 1.0.1 (2026-11-18)`
for each release in the changelog.

For the initial deployment, select **GitHub Actions** under **Settings →
Pages → Build and deployment → Source**. Under **Settings → Environments →
github-pages**, allow tags matching `r/v*.*.*` in the deployment rules.
Pull requests build the site for validation. Pushing an `r/vX.Y.Z` tag that
matches `r/DESCRIPTION` updates the site once the GitHub release succeeds.
Each release replaces the previous site at the same URL.

## Screenshots

![Instruction Files](img/ins-files.png)
![Tabular Output](img/tabular-output.png)
![Graphs](img/graphs.png)
![Graphs Light](img/graphs-blinding.png)
![Runners](img/runners.png)
