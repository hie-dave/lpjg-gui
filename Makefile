SLN=src/LpjGuess.sln

# Defaults (override on CLI):
RID ?= linux-x64
PLAT ?= manylinux2014_x86_64
TFM ?= net11.0
PUBLISH_OUT := publish/$(RID)
PY_PACKAGE_DIR := python/lpjguess/runner
RIDS_ROOT := $(PY_PACKAGE_DIR)/rids
PKG_RIDS_DIR := $(RIDS_ROOT)/$(RID)
DIST_DIR := python/dist
BUILD_DIR := python/build
EGG_INFO := python/lpjguess_runner.egg-info
PY_CACHE := $(PY_PACKAGE_DIR)/__pycache__
R_PUBLISH_OUT := publish/r/$(RID)
R_RUNNER_DIR := r/inst/runner
R_RUNNER_FILE := lpjg-experiment$(if $(filter win-%,$(RID)),.exe)
VENV ?= .venv

WHEEL := $(DIST_DIR)/lpjguess_runner-*-none-$(PLAT).whl

.PHONY: clean build run check coverage clean-py publish stage wheel install dev install-venv install-user clean-venv publish-r stage-r docs-r site-r check-r

build:
	dotnet build $(SLN)

clean: clean-py
	dotnet clean $(SLN)
	rm -rf coverage src/LpjGuess.Tests/TestResults publish $(R_RUNNER_DIR) r/BinaryFiles
	rm -rf $(DIST_DIR) $(BUILD_DIR) $(EGG_INFO) $(PY_CACHE)
	rm -rf lpjguessRunner_*.tar.gz

run:
	dotnet run --project src/LpjGuess.Frontend

check:
	dotnet test --collect:"XPlat Code Coverage" $(SLN)

# dotnet tool install -g dotnet-reportgenerator-globaltool
coverage: check
	reportgenerator -reports:"**/coverage.cobertura.xml" -targetdir:"coverage" -reporttypes:Html
	xdg-open coverage/index.html

# -----------------------------
# Packaging for Python (wheel)
# -----------------------------

clean-py: clean-venv
	# Remove last publish output and all staged RID payloads
	rm -rf $(PUBLISH_OUT) $(RIDS_ROOT)
	# Remove Python build artifacts
	rm -rf $(DIST_DIR) $(BUILD_DIR) $(EGG_INFO) $(PY_CACHE)
	# Also remove any stray egg-info under python/ (defensive)
	find python -maxdepth 1 -type d -name "*.egg-info" -exec rm -rf {} +

# Publish .NET Runner framework-dependent for the given RID/TFM
publish:
	dotnet publish src/LpjGuess.Runner -c Release -f $(TFM) -r $(RID) --self-contained false -o $(PUBLISH_OUT)

# Stage managed payload into the Python package rids/<rid>
stage: publish
	mkdir -p $(PKG_RIDS_DIR)
	cp -v $(PUBLISH_OUT)/* $(PKG_RIDS_DIR)/

# Build the wheel
wheel: stage
	cd python && python -m build --wheel
	python -m wheel tags --platform-tag $(PLAT) $(DIST_DIR)/lpjguess_runner-*-none-any.whl
	rm $(DIST_DIR)/lpjguess_runner-*-none-any.whl

venv:
	python -m venv $(VENV)
	. $(VENV)/bin/activate && python -m pip install -U pip

# Remove local virtual environment (optional)
clean-venv:
	rm -rf $(VENV)

# Install the wheel into the current Python environment
install: wheel
	python -m pip install --force-reinstall $(WHEEL)

# Install the wheel into a local virtual environment
install-venv: wheel venv
	. $(VENV)/bin/activate && pip install --force-reinstall $(WHEEL)

# Install the wheel for the current user (avoids system site-packages)
install-user: wheel
	pip install --user --force-reinstall $(WHEEL)

# Convenience: one-shot local dev flow (no install)
dev: clean-py publish stage wheel

# -----------------------------
# Packaging for R
# -----------------------------

clean-r:
	rm -rf $(R_PUBLISH_OUT) $(R_RUNNER_DIR) r/BinaryFiles r/docs
	rm -rf r/man/*.Rd
	rm -f lpjguessRunner_*.tar.gz

# Self-contained single-file CLI payload. Build one R source archive per target RID.
publish-r:
	dotnet publish src/LpjGuess.Runner.CLI -c Release -f $(TFM) -r $(RID) --self-contained true -p:UseAppHost=true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o $(R_PUBLISH_OUT)

stage-r: publish-r
	rm -rf $(R_RUNNER_DIR)
	mkdir -p $(R_RUNNER_DIR)
	cp $(R_PUBLISH_OUT)/$(R_RUNNER_FILE) $(R_RUNNER_DIR)/
	printf '%s\n' 'inst/runner/$(R_RUNNER_FILE)' > r/BinaryFiles

docs-r:
	Rscript -e 'roxygen2::roxygenise("r", roclets = "rd")'

site-r: docs-r
	Rscript r/pkgdown/build.R

build-r: clean-r stage-r docs-r
	R CMD build r

check-r: build-r
	R CMD build r
	R CMD check --no-manual lpjguessRunner_*.tar.gz
