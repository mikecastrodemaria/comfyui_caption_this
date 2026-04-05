import os
import sys

LOG = "E:/ComfyUI/download_joycaption_log.txt"

with open(LOG, "w") as f:
    f.write("=== JoyCaption Download Log ===\n\n")

def log(msg):
    print(msg)
    with open(LOG, "a") as f:
        f.write(msg + "\n")

target_dir = "E:/ComfyUI/models/Joy_caption/cgrkzexw-599808"

try:
    os.makedirs(target_dir, exist_ok=True)
    os.makedirs(os.path.join(target_dir, "text_model"), exist_ok=True)
    log(f"Target: {target_dir}")
    log(f"Dir exists: {os.path.exists(target_dir)}")

    from huggingface_hub import hf_hub_download
    log("huggingface_hub imported OK")

    files = [
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/clip_model.pt"),
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/image_adapter.pt"),
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/text_model/adapter_config.json"),
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/text_model/adapter_model.safetensors"),
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/text_model/special_tokens_map.json"),
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/text_model/tokenizer.json"),
        ("fancyfeast/joy-caption-alpha-two", "cgrkzexw-599808/text_model/tokenizer_config.json"),
    ]

    base_dir = os.path.join(target_dir, "..")

    for repo_id, filename in files:
        local_name = filename.replace("cgrkzexw-599808/", "")
        dest = os.path.join(target_dir, local_name)
        if os.path.exists(dest):
            log(f"[SKIP] {local_name} already exists")
            continue
        log(f"[DOWNLOAD] {local_name}...")
        try:
            downloaded = hf_hub_download(
                repo_id=repo_id,
                filename=filename,
                local_dir=base_dir,
            )
            log(f"  -> OK: {downloaded}")
        except Exception as e:
            log(f"  -> ERROR: {type(e).__name__}: {e}")

    log("\nVerifying...")
    for f in ["clip_model.pt", "image_adapter.pt", "text_model/tokenizer.json", "text_model/adapter_config.json"]:
        path = os.path.join(target_dir, f)
        if os.path.exists(path):
            size_mb = os.path.getsize(path) / (1024*1024)
            log(f"  [OK] {f} ({size_mb:.1f} MB)")
        else:
            log(f"  [MISSING] {f}")

    log("\nDone!")

except Exception as e:
    log(f"FATAL ERROR: {type(e).__name__}: {e}")
    import traceback
    log(traceback.format_exc())
