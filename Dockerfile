FROM ghcr.io/ai-dock/comfyui:latest-cuda

# Link container package directly to your GitHub Repository
LABEL org.opencontainers.image.source="https://github.com/adminsharmasecureservicescausa/nebiusupscale"

WORKDIR /app

# Install dependencies and utilities
RUN apt-get update && apt-get install -y \
    s3fs \
    dos2unix \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Copy repository scripts
COPY . /app

# Convert Windows CRLF line endings to Linux LF and set execution permissions
RUN dos2unix /app/entrypoint.sh && chmod +x /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]