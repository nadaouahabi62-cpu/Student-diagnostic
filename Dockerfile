# ============================================================
# Lightweight RunPod Worker
# ============================================================

FROM nvidia/cuda:12.1.1-base-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive

# ── System packages ───────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3.10 python3-pip \
        libglib2.0-0 libgl1 \
        curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/python3.10 /usr/bin/python

# ── Ollama ────────────────────────────────────────────────────
ARG OLLAMA_VERSION=0.6.5
RUN curl -fsSL https://ollama.com/install.sh | OLLAMA_VERSION=${OLLAMA_VERSION} sh

# ── Python packages ───────────────────────────────────
# torch / paddle / transformers / opencv live on the volume
RUN python -m pip install --no-cache-dir --upgrade pip && \
    python -m pip install --no-cache-dir \
        "runpod" \
        "requests" \
        "numpy==1.26.4" \
        "Pillow" \
    && python -m pip cache purge

# ── Volume paths ──────────────────────────────────────────────
ENV PADDLE_HOME=/runpod-volume/paddle-cache
ENV PADDLEOCR_HOME=/runpod-volume/paddle-cache/.paddleocr
ENV PPOCR_HOME=/runpod-volume/paddle-cache/.paddleocr
ENV PADDLEX_HOME=/runpod-volume/paddle-cache/.paddlex
ENV HF_HOME=/runpod-volume/hf-cache/huggingface
ENV TRANSFORMERS_CACHE=/runpod-volume/hf-cache/huggingface
ENV OLLAMA_MODELS=/runpod-volume/ollama-models
ENV OLLAMA_HOST=127.0.0.1:11434
ENV OLLAMA_ORIGINS=*
ENV FLAGS_use_mkldnn=0
ENV PADDLE_DISABLE_MKLDNN=1
ENV PYTHONPATH=/runpod-volume/pypackages

COPY handler.py /handler.py
CMD ["python", "-u", "/handler.py"]