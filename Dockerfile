FROM ghcr.io/ai-dock/comfyui:latest-cuda

# Install Ultimate SD Upscale and s3fs for Nebius bucket mounting
RUN apt-get update && apt-get install -y s3fs fuse && \
    cd /opt/ComfyUI/custom_nodes && \
    git clone https://github.com/ssitu/ComfyUI_UltimateSDUpscale --recursive

WORKDIR /app

COPY workflow_api.json /app/workflow_api.json
COPY run_usdu_batch.py /app/run_usdu_batch.py
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

# Use the shell script to mount S3 before running Python
ENTRYPOINT ["/app/entrypoint.sh"]