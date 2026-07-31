#!/bin/bash
# entrypoint.sh

# 1. Setup S3 Credentials for s3fs
echo "$S3_ACCESS_KEY:$S3_SECRET_KEY" > /etc/passwd-s3fs
chmod 600 /etc/passwd-s3fs

mkdir -p /mnt/data

# 2. Mount the Nebius S3 Bucket
# Replace the URL with your specific Nebius region S3 endpoint
echo "Mounting Nebius Object Storage..."
s3fs $S3_BUCKET_NAME /mnt/data \
    -o passwd_file=/etc/passwd-s3fs \
    -o url=https://storage.eu-north1.nebius.cloud \
    -o use_path_request_style \
    -o allow_other \
    -o uid=$(id -u) -o gid=$(id -g)

# 3. Create symlinks so ComfyUI sees models stored in your bucket
# This prevents you from downloading 20GB of models every time a job boots!
mkdir -p /mnt/data/models/checkpoints
mkdir -p /mnt/data/models/controlnet
mkdir -p /mnt/data/models/upscale_models

ln -s /mnt/data/models/checkpoints/sd_xl_base_1.0.safetensors /opt/ComfyUI/models/checkpoints/
ln -s /mnt/data/models/controlnet/controlnet-tile-sdxl.safetensors /opt/ComfyUI/models/controlnet/
ln -s /mnt/data/models/upscale_models/RealESRGAN_x4plus.pth /opt/ComfyUI/models/upscale_models/

# 4. Start the Batch Script
export INPUT_DIR="/mnt/data/input"
export OUTPUT_DIR="/mnt/data/output"

echo "Storage mounted. Starting upscale batch job..."
exec python /app/run_usdu_batch.py