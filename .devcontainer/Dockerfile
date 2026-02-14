# Lightweight Node 20 + Python 3.11 dev container
FROM mcr.microsoft.com/devcontainers/base:ubuntu-22.04

# Avoid prompts during package installation
ARG DEBIAN_FRONTEND=noninteractive

# Install Node.js 20 LTS and Python 3.11 in a single layer
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
  && add-apt-repository ppa:deadsnakes/ppa -y \
  && apt-get update \
  && apt-get install -y --no-install-recommends \
    nodejs \
    python3.11 python3.11-venv python3.11-dev python3-pip \
  && update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.11 1 \
  && update-alternatives --install /usr/bin/python python /usr/bin/python3.11 1 \
  && npm install -g pnpm@latest \
  && apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Install uv (fast Python package manager) as vscode user
USER vscode
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# Set up PATH for uv
ENV PATH="/home/vscode/.local/bin:/home/vscode/.cargo/bin:$PATH"

LABEL maintainer="Sowtee Devcontainer"
