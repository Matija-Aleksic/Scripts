import subprocess
from pathlib import Path
from bs4 import BeautifulSoup
from datetime import datetime, timezone

HTML_FILE = "memories_history.html"
MEDIA_DIR = Path(".")

def get_mime_type(path):
    result = subprocess.run(
        ["file", "--mime-type", "-b", str(path)],
        capture_output=True,
        text=True
    )
    return result.stdout.strip()

def parse_memories():
    with open(HTML_FILE, "r", encoding="utf-8") as f:
        soup = BeautifulSoup(f, "lxml")

    memories = []

    for row in soup.find_all("tr")[1:]:
        cols = row.find_all("td")
        if len(cols) < 3:
            continue

        date_str = cols[0].text.strip()
        media_type = cols[1].text.strip().lower()
        location_str = cols[2].text.strip()

        try:
            dt = datetime.strptime(date_str, "%Y-%m-%d %H:%M:%S UTC")
            dt = dt.replace(tzinfo=timezone.utc)
        except Exception:
            continue

        lat = lon = None
        if "Latitude, Longitude:" in location_str:
            try:
                coords = location_str.split(":")[1].strip()
                lat, lon = map(float, coords.split(","))
                if lat == 0.0 and lon == 0.0:
                    lat = lon = None
            except Exception:
                pass

        memories.append({
            "datetime": dt,
            "type": media_type,
            "lat": lat,
            "lon": lon,
        })

    return memories


def write_metadata(file, mem):
    cmd = [
        "exiftool",
        "-overwrite_original",
        f"-DateTimeOriginal={mem['datetime'].strftime('%Y:%m:%d %H:%M:%S')}",
        f"-CreateDate={mem['datetime'].strftime('%Y:%m:%d %H:%M:%S')}",
    ]

    if mem["lat"] is not None and mem["lon"] is not None:
        cmd += [
            f"-GPSLatitude={mem['lat']}",
            f"-GPSLongitude={mem['lon']}",
            "-GPSLatitudeRef=N" if mem["lat"] >= 0 else "-GPSLatitudeRef=S",
            "-GPSLongitudeRef=E" if mem["lon"] >= 0 else "-GPSLongitudeRef=W",
        ]

    cmd.append(str(file))
    subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    memories = parse_memories()
    print(f"Loaded {len(memories)} memories")

    files = sorted(
        [f for f in MEDIA_DIR.iterdir() if f.is_file()],
        key=lambda f: f.stat().st_mtime
    )

    image_files = []
    video_files = []

    for f in files:
        mime = get_mime_type(f)
        if mime.startswith("image/"):
            image_files.append(f)
        elif mime.startswith("video/"):
            video_files.append(f)

    mem_images = [m for m in memories if m["type"] == "image"]
    mem_videos = [m for m in memories if m["type"] == "video"]

    print(f"Images: {len(image_files)} files ↔ {len(mem_images)} memories")
    print(f"Videos: {len(video_files)} files ↔ {len(mem_videos)} memories")

    for file, mem in zip(image_files, mem_images):
        write_metadata(file, mem)
        print(f"✔ {file.name}")

    for file, mem in zip(video_files, mem_videos):
        write_metadata(file, mem)
        print(f"✔ {file.name}")

    print("\nDone.")


if __name__ == "__main__":
    main()
