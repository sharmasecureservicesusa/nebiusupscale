import json
import os
import time
import urllib.request
import subprocess

COMFY_URL = "http://127.0.0.1:8188"

def start_comfy_server():
    """Boots ComfyUI in headless API mode background process."""
    print("Starting headless ComfyUI engine...")
    proc = subprocess.Popen(
        ["python", "/opt/ComfyUI/main.py", "--port", "8188", "--disable-auto-launch"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL
    )
    # Wait for server readiness
    while True:
        try:
            urllib.request.urlopen(f"{COMFY_URL}/system_stats")
            print("ComfyUI server is ready.")
            break
        except Exception:
            time.sleep(1)
    return proc

def queue_prompt(prompt_workflow):
    """Submits the JSON workflow to the ComfyUI API."""
    data = json.dumps({"prompt": prompt_workflow}).encode('utf-8')
    req = urllib.request.Request(f"{COMFY_URL}/prompt", data=data, headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req) as response:
        return json.loads(response.read())

def run_batch():
    server = start_comfy_server()
    
    input_dir = os.getenv("INPUT_DIR", "/mnt/data/input")
    output_dir = os.getenv("OUTPUT_DIR", "/mnt/data/output")
    
    # Load your exported ComfyUI workflow (API Format)
    with open("/app/workflow_api.json", "r") as f:
        base_workflow = json.load(f)

    images = [f for f in os.listdir(input_dir) if f.lower().endswith(('png', 'jpg', 'jpeg', 'webp'))]

    for img_name in images:
        print(f"Processing {img_name} with Ultimate SD Upscale...")
        
        # Target node IDs from your exported workflow_api.json
        # Node 1: LoadImage | Node 2: SaveImage
        base_workflow["1"]["inputs"]["image"] = os.path.join(input_dir, img_name)
        base_workflow["2"]["inputs"]["filename_prefix"] = f"upscaled_{os.path.splitext(img_name)[0]}"

        # Trigger workflow
        response = queue_prompt(base_workflow)
        prompt_id = response["prompt_id"]

        # Wait until processing is complete
        while True:
            history_req = urllib.request.urlopen(f"{COMFY_URL}/history/{prompt_id}")
            history = json.loads(history_req.read())
            if prompt_id in history:
                print(f"Finished {img_name}")
                break
            time.sleep(2)

    print("Batch complete. Terminating container job.")
    server.terminate()

if __name__ == "__main__":
    run_batch()