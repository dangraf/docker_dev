FROM nvidia/cuda:13.3.0-runtime-ubuntu26.04

# Förhindra interaktiva frågor under installationen
ENV DEBIAN_FRONTEND=noninteractive

# Installera systemberoenden, Node.js (för Claude Code) och Git
# Ubuntu 26.04 har färska paket, så vi kan hämta nodejs direkt eller via officiella repo
RUN apt-get update && apt-get install -y \
    wget \
    git \
    curl \
    openssh-client \
    build-essential \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Installera Claude Code globalt via NPM
RUN npm install -g @anthropic-ai/claude-code

# Installera Miniconda
RUN wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh \
    && bash /tmp/miniconda.sh -b -p /opt/conda \
    && rm /tmp/miniconda.sh
ENV PATH=/opt/conda/bin:$PATH

# GODKÄNN VILLKOREN HÄR:
RUN conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main \
    && conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r

# Skapa conda-miljö (kommer nu att fungera)
RUN conda create -n dev_env python=3.12 -y \
    && conda run -n dev_env conda install -y pandas numpy matplotlib jupyterlab -c conda-forge

# Skapa conda-miljö med Python 3.11 eller 3.12 (det du föredrar) och grundpaket
RUN conda create -n dev_env python=3.12 -y \
    && conda run -n dev_env conda install -y pandas numpy matplotlib jupyterlab -c conda-forge

# Installera PyTorch med CUDA 13-kompatibilitet (eller senaste stabila via pip)
RUN conda run -n dev_env pip install torch torchvision torchaudio

# Aktivera conda-miljön i bash-profilen
RUN echo "conda activate dev_env" >> ~/.bashrc

WORKDIR /workspace

EXPOSE 8888
CMD ["conda", "run", "--no-capture-output", "-n", "dev_env", "jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root"]
