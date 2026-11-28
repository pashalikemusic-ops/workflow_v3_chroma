# Studio image: Chroma1-HD (text→image) + Qwen-Image-Edit-2511 Rapid-AIO v19 (face reference) + 4x-UltraSharp
# Output is saved with core SaveAnimatedWEBP (lossy) — 4K PNG would exceed the ~20 MB RunPod response cap
FROM runpod/worker-comfyui:5.10.0-base

# wget for model downloads (present in base, install just in case)
RUN command -v wget || (apt-get update && apt-get install -y --no-install-recommends wget && rm -rf /var/lib/apt/lists/*)

# Fails the build if a download came back empty/truncated
RUN printf '#!/bin/sh\nset -e\nwget -q --tries=3 -O "$1" "$2"\nsz=$(stat -c%%s "$1")\necho "$1: $sz bytes"\n[ "$sz" -gt "$3" ]\n' > /usr/local/bin/getm && chmod +x /usr/local/bin/getm

# Chroma 1 HD (fp8) + Flan-T5 XXL + FLUX VAE
RUN mkdir -p /comfyui/models/diffusion_models /comfyui/models/clip /comfyui/models/vae /comfyui/models/checkpoints /comfyui/models/upscale_models
RUN getm /comfyui/models/diffusion_models/Chroma1-HD-fp8mixed-final.safetensors \
    "https://huggingface.co/silveroxides/Chroma1-HD-fp8-scaled/resolve/main/Chroma1-HD-fp8mixed-final.safetensors" 8000000000
RUN getm /comfyui/models/clip/flan-t5-xxl_fp8_scaled.safetensors \
    "https://huggingface.co/silveroxides/flan-t5-xxl-encoder-only/resolve/main/flan-t5-xxl_float8_e4m3fn_scaled_stochastic.safetensors" 4000000000
RUN getm /comfyui/models/vae/ae.safetensors \
    "https://huggingface.co/cocktailpeanut/xulf-dev/resolve/main/ae.safetensors" 300000000

# Qwen-Image-Edit-2511 Rapid-AIO v19 (Phr00t): model + text encoder + VAE in one checkpoint, 4-8 steps, CFG 1
RUN getm /comfyui/models/checkpoints/Qwen-Rapid-AIO-NSFW-v19.safetensors \
    "https://huggingface.co/Phr00t/Qwen-Image-Edit-Rapid-AIO/resolve/main/v19/Qwen-Rapid-AIO-NSFW-v19.safetensors" 28000000000

# 4x-UltraSharp upscaler
RUN getm /comfyui/models/upscale_models/4x-UltraSharp.pth \
    "https://huggingface.co/Kim2091/UltraSharp/resolve/main/4x-UltraSharp.pth" 60000000
