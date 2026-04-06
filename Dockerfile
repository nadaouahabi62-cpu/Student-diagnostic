# ============================================================
# RunPod Serverless Worker — Student Diagnostic System
# ============================================================
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# ── System runtime deps ──────────────────────────────────────
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        python3.10 python3-pip \
        libglib2.0-0 libgl1 \
        curl ca-certificates \
        libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf /usr/bin/python3.10 /usr/bin/python

# ── Ollama binary ────────────────────────────────────────────────
ARG OLLAMA_VERSION=0.7.0
RUN curl -fsSL https://ollama.com/install.sh \
        | OLLAMA_VERSION=${OLLAMA_VERSION} sh \
    && apt-get purge -y --auto-remove curl \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

# ── Minimal Python runtime ────────────────────────────────────
RUN python -m pip install --no-cache-dir --upgrade pip \
    && python -m pip install --no-cache-dir \
        runpod \
        requests \
        "numpy==1.24.4" \
        Pillow \
    && python -m pip cache purge

# ── Environment ───────────────────────────────────────────────
ENV PADDLE_HOME=/runpod-volume/paddle-cache/.paddleocr \
    PADDLEOCR_HOME=/runpod-volume/paddle-cache/.paddleocr \
    PPOCR_HOME=/runpod-volume/paddle-cache/.paddleocr \
    PADDLEX_HOME=/runpod-volume/paddle-cache/.paddlex \
    HF_HOME=/runpod-volume/hf-cache/huggingface \
    TRANSFORMERS_CACHE=/runpod-volume/hf-cache/huggingface \
    FLAGS_use_mkldnn=0 \
    PADDLE_DISABLE_MKLDNN=1 \
    OLLAMA_MODELS=/runpod-volume/ollama-models \
    OLLAMA_HOST=127.0.0.1:11434 \
    OLLAMA_ORIGINS=* \
    OLLAMA_KEEP_ALIVE=15m \
    OLLAMA_FLASH_ATTENTION=1 \
    PYTHONPATH=/runpod-volume/pypackages \
    OLLAMA_MAX_LOADED_MODELS=1 \
    VISION_DEFAULT_CTX=65536 \
    TEXT_DEFAULT_CTX=16384

COPY handler.py /handler.py
CMD ["python3.10", "-u", "/handler.py"]
