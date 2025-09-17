# How to Use Numba's Github Action workflows

This document explains the structure and execution flow of GitHub Actions (GHA) workflows used to build and test the Numba conda packages and wheels across major platforms. It serves as documentation for contributors and maintainers.

## Prerequisites

Github workflows on numba can be triggered using Github web-interface, or using gh-cli. Before triggering workflows, ensure you have:

1. **Appropriate GitHub permissions**
   - You need write access to the repository to trigger workflows.

2. **For CLI usage (optional):**
   - GitHub CLI installed - For command-line workflow execution.
     - [GitHub CLI quickstart guide](https://docs.github.com/en/github-cli/github-cli/quickstart)
   - Personal Access Token (PAT) - Required for GitHub CLI authentication.
     ```bash
     export GITHUB_TOKEN=personal_access_token
     gh auth login --with-token
     ```

## Method 1: Using GitHub Web Interface

![GitHub Actions Web Interface](https://github.com/user-attachments/assets/89d54e51-2308-425f-8f04-54f011a36098)

To run a workflow using the GitHub web interface:

1. Navigate to the "Actions" tab in the Numba repository
2. Select the workflow you want to run from left panel (e.g., numba_linux-64_conda_builder.yml)
3. Click the "Run workflow" dropdown button
4. Select the branch (typically main)
5. Optionally specify llvmlite_run_id if using a specific llvmlite build
6. Click "Run workflow"

## Method 2: Using GitHub CLI (Recommended for Bulk Operations)

To kickoff individual workflow:
```bash
# Ensure you're in the repository root
gh workflow run .github/workflows/numba_linux-64_conda_builder.yml --ref main --repo numba/numba
```

To kickoff conda package builds on all platforms:
```bash
# Export GitHub token for authentication
export GITHUB_TOKEN=your_personal_access_token

# Run all conda builder workflows
cd .github/workflows; for workflow in numba_*conda_builder.yml; do gh workflow run $workflow --ref main --repo numba/numba; done
```

To kickoff wheel builds on all platforms:
```bash
# Ensure GitHub token is set
export GITHUB_TOKEN=your_personal_access_token

# Run all wheel builder workflows
cd .github/workflows; for workflow in numba_*wheel_builder.yml; do gh workflow run $workflow --ref main --repo numba/numba; done
```

### Using Custom llvmlite builds

To use a specific llvmlite build from a previous workflow run:
1. Obtain the workflow run ID from the llvmlite repository's Actions tab.
2. Add this ID to the llvmlite_run_id input parameter:
```bash
gh workflow run .github/workflows/numba_linux-64_conda_builder.yml --ref main -f llvmlite_run_id=12345678
```

## Monitoring Workflow Progress

![Workflow Progress Monitoring](https://github.com/user-attachments/assets/18317d0c-8954-4f9b-a0f5-711e70e21ad7)

To monitor the progress of a running workflow:

1. Navigate to the "Actions" tab
2. Select the running workflow 
3. Monitor the visual progress graph
4. Click on specific jobs to view detailed logs

The workflow interface will show you:
- A summary of all jobs (build and test jobs for different Python versions)
- Visual progress indicators for each job
- Execution time for each step
- Produced artifacts at the bottom of the page

# Implementation details

## Numba conda builder workflows

Numba uses separate workflow files for each supported platform:

* [**numba_linux-64_conda_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_linux-64_conda_builder.yml)
* [**numba_linux-arm64_conda_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_linux-arm64_conda_builder.yml)
* [**numba_osx-64_conda_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_osx-64_conda_builder.yml)
* [**numba_osx-arm64_conda_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_osx-arm64_conda_builder.yml)
* [**numba_win-64_conda_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_win-64_conda_builder.yml)

Each conda package builder workflow has three major job types:

* **load-matrix**: 
  - Parses build and test matrices from [conda_workflow_matrix.json] (https://github.com/numba/numba/blob/main/.github/workflows/conda_workflow_matrix.json) or 
[wheel_workflow_matrix.json](https://github.com/numba/numba/blob/main/.github/workflows/wheel_workflow_matrix.json).
  - Outputs JSON configurations for subsequent jobs.

* **\*-build-conda**: 
  - Builds conda packages for each Python/NumPy version combination
  - Builds the conda package under miniconda env, using conda build.
  - Creates artifacts with platform and Python version-specific names 
    (eg. numba_linux-64_conda_py3.10)

* **\*-test-conda**: 
  - Tests the built package under miniconda env, with conda build –test.
  - Validates both the build process and runtime functionality.
  - Ensures compatibility across the NumPy version spectrum.

## Numba wheel builder workflows

Numba wheel building workflows create Python wheel distributions (bdist) and source distributions (sdist) for PyPI publishing:

* [**numba_linux-64_wheel_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_linux-64_wheel_builder.yml)
* [**numba_linux-arm64_wheel_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_linux-arm64_wheel_builder.yml)
* [**numba_osx-64_wheel_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_osx-64_wheel_builder.yml)
* [**numba_osx-arm64_wheel_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_osx-arm64_wheel_builder.yml)
* [**numba_win-64_wheel_builder.yml**](https://github.com/numba/numba/blob/main/.github/workflows/numba_win-64_wheel_builder.yml)

Each wheel builder workflow has three major job types:

* **load-matrix**: 
  - Parses wheel build matrices from [wheel_workflow_matrix.json](https://github.com/numba/numba/blob/main/.github/workflows/wheel_workflow_matrix.json).
  - Outputs JSON configurations for wheel building jobs.

* **\*-build**: 
  - Builds Python wheels for each Python/NumPy version combination
  - **Linux platforms**: Uses manylinux Docker containers for compatibility
  - **macOS platforms**: Uses native runners with SDK setup and dylib patching
  - Creates artifacts with platform and Python version-specific names
    (eg. numba-linux-64-py3.10-np1.26)
  - Builds source distribution (sdist) once per workflow (Python 3.10)

* **\*-test**: 
  - Runs the Numba test suite to ensure wheel integrity
  - Verifies proper library linking and dependencies

## Common Workflow file structure

### 1. Triggers

```yaml
on:
  pull_request:
    paths:
      - .github/workflows/<platform>_conda_builder.yml
      - buildscripts/condarecipe.local/**
  workflow_dispatch:
    inputs:
      llvmlite_run_id: 
```

- **Pull Request**: Automatically triggers when workflow files or conda recipe files are changed
- **Manual Dispatch**: Allows manual execution with optional llvmlite dependency specification

### 2. Concurrency 

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.sha }}
  cancel-in-progress: true
```

This configuration prevents redundant builds by automatically canceling outdated workflow runs when new changes are pushed to the same PR.

### 3. Matrix Load Job

Each workflow starts with load-matrix, which extracts JSON build/test matrix for the target platform using jq.

## Platform-Specific Configurations

### GitHub Runners

Each platform uses a specific GitHub runner:

| Platform | GHA runner-label | Notes |
|----------|-----------------|-------|
| linux-arm64 | ubuntu-24.04-arm | ARM64 - [Image info](https://github.com/actions/partner-runner-images/blob/main/images/arm-ubuntu-24-image.md) |
| linux-64 | ubuntu-latest | X86_64 - [Image info](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md) |
| osx-64 | macos-13 | X86_64 (Intel macOS) - [Image info](https://github.com/actions/runner-images/blob/main/images/macos/macos-13-Readme.md) |
| osx-arm64 | macos-14 | ARM64 (Apple Silicon macOS) - [Image info](https://github.com/actions/runner-images/blob/main/images/macos/macos-14-Readme.md) |
| win-64 | windows-2019 | X86_64 - [Image info](https://github.com/actions/runner-images/blob/main/images/windows/Windows2019-Readme.md) |

## Shared Scripts and Resources

### Common Scripts (`./buildscripts/github`)

* **Recipe:** `buildscripts/condarecipe.local/`
  * This directory contains recipe to build numba conda package and test script.

* **Build environment setup:** `./buildscripts/github/setup_platform.sh`
  * This script helps setup platform-specific, non-common environment setup and dependencies installation required on build environments before conda-build.
  * Currently used on the osx-64 workflow where it is invoked using: 
    ```bash
    ./buildscripts/github/setup_platform.sh "osx-64"
    ```
  * Sets up macos-sdk 10.10 to use compatible toolchain with conda build.
  * Reference: [Conda-build compiler tools documentation](https://docs.conda.io/projects/conda-build/en/stable/resources/compiler-tools.html#macos-sdk)
* **Linux wheel builder:** `build_wheel_linux.sh`
  * Builds Numba wheels inside manylinux containers.
  * Used by `numba_linux-64_wheel_builder.yml` and `numba_linux-arm64_wheel_builder.yml` workflows.
  * Usage: 
    ```bash
    build_wheel_linux.sh <python_executable> <use_tbb> <numpy_version> <llvmlite_wheel_path> <wheels_index_url>
    ```

* **Linux wheel repair:** `repair_wheel_linux.sh`
  * Repairs and patches Numba wheels for Linux platforms using auditwheel.
  * Handles library patching for TBB and OpenMP dependencies.
  * Used by `numba_linux-64_wheel_builder.yml` and `numba_linux-arm64_wheel_builder.yml` workflows.
  * Usage:
    ```bash
    repair_wheel_linux.sh <python_executable> <use_tbb> <wheel_dir>
    ```

* **macOS dylib patching:** `patch_wheel_dylib.py`
  * Python script to patch dynamic library references in macOS wheels.
  * Fixes @rpath references to ensure proper library loading.
  * Used by `numba_osx-64_wheel_builder.yml` and `numba_osx-arm64_wheel_builder.yml` workflows.
  * Usage:
    ```bash
    python patch_wheel_dylib.py <wheel_file>
    ```

* **SDK verification:** `MacOSX10.10.sdk.checksum`
  * Checksum file for verifying the integrity of the downloaded macOS SDK.
  * Used by `setup_platform.sh` during macOS builds.

### LLVM Dependency Handling

The workflows can use llvmlite (a critical dependency) from two sources:

1. **numba/label/dev channel** (default)
   ```bash
   LLVMLITE_CHANNEL="${{ env.CONDA_CHANNEL_NUMBA }}"
   ```

2. **Direct artifact from llvmlite workflow** (when llvmlite_run_id is provided)
   ```bash
   LLVMLITE_CHANNEL="file://${{ github.workspace }}/llvmlite_conda"
   ```

## Known Issues and Workarounds

The following are common issues encountered when working with Numba's GitHub Action workflows and their solutions:
#### macOS (osx-64)
**Issue:** Newer toolchain on GHA runners incompatible with conda build. You might see this error when using conda build on osx-64 systems with newer toolchains-
```
ld: unsupported tapi file type '!tapi-tbd' in YAML file '/Applications/Xcode_15.2.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/lib/libSystem.tbd' for architecture x86_64
    clang-14: error: linker command failed with exit code 1 (use -v to see invocation)
    ninja: build stopped: subcommand failed.
```
  
**Solution:** Download and use older SDK (MacOSX10.10) with passing `CONDA_BUILD_SYSROOT` as variant to conda build:
```bash
conda build ... \
--variants '{"CONDA_BUILD_SYSROOT": "/opt/MacOSX10.10.sdk"}' \
...
```
older compatible sdk download logic is kept here: [numba/buildscripts/github/setup_platform.sh](https://github.com/numba/numba/blob/main/buildscripts/github/setup_platform.sh)


#### Linux (linux-64 and linux-arm64)
**Issue:** Silent failures in tests difficult to debug  
**Solution:** Install `glibc-tools` and use `catchsegv` to capture debug info:
```bash
$SEGVCATCH python -m numba.runtests -b -m $TEST_NPROCS -- $TESTS_TO_RUN
```

### Dependency Management Issues

#### NumPy Version Control
**Issue:** The `--numpy` flag not respected by `conda build --test`  
**Solution:** Use `--extra-deps` instead:
```bash
conda build --test --extra-deps numpy=... blas=*=openblas
```

#### BLAS Conflicts
**Issue:** MKL pulls in intel-openmp, conflicting with llvm-openmp  
**Solution:** Enforce OpenBLAS in build and test commands:
```bash
conda build --debug -c $LLVMLITE_CHANNEL -c defaults \
            --python=${{ matrix.python-version }} \
            --numpy=${{ matrix.numpy_build }} blas=*=openblas \
            buildscripts/condarecipe.local/
```

#### PyCC Compatibility
**Issue:** PyCC relies on deprecated distutils  
**Solution:**
- Skip PyCC tests on linux-arm64
- Disable PyCC tests on Windows for Python 3.13+

#### TBB Linking
**Issue:** pip-installed TBB libraries not visible to link loader  
**Status:** Solution under investigation

### Wheel Building Issues

#### Manylinux Compatibility
**Issue:** Native Linux wheels may violate manylinux ABI rules  
**Solution:** Build and repair wheels inside manylinux2014 Docker containers:
```bash
docker run --rm -v ${{ github.workspace }}:/io quay.io/pypa/manylinux2014_x86_64 \
           /io/buildscripts/github/build_wheel_linux.sh ...
```

## Tooling and Dependencies

### Current Tools

* **Renovate** - Automated dependency management for pinning GitHub Actions versions
  - Keeps workflow actions up-to-date with security patches
  - Automatically creates pull requests for action updates

### Work in Progress
  - Add trigger based on label - "gha_build_and_test" or similar. This would allow contributors to run conda package build and test when PR is ready for review.
  - Consolidate workflows (currently platform-specific) to conda and wheel builders. This helps kick off one workflow run and monitor one place for all platforms.
  - Abstract out GHA practices and common platform-specific (repo-agnostic) logic needed to be maintained at one place - numba/numba-gha. This would help version control, track changes and broadcast GHA related changes are made across workflows on multiple project repos. 

### Under Consideration

* **delocate** - macOS wheel patching tool
  - Alternative to current `patch_wheel_dylib.py` script

* **cibuildwheel** - Cross-platform wheel building
  - Standardized approach to building wheels across multiple platforms
  - Could potentially replace current Docker-based manylinux approach
