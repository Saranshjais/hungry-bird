"""Put the prepared photos (vendor_photos_to_publish.csv) on their shops through the admin API.

    python publish_vendor_photos.py                 check only, changes nothing
    python publish_vendor_photos.py --publish       upload the photos and update the shops

Asks for a Super Admin login; the password is never stored. A shop is skipped when its name differs from
the list or it already has a photo of its own (only empty and stock pictures are replaced). Safe to rerun.
Previous picture links are saved to photos_replaced.csv so a change can be undone.
"""
import argparse
import csv
import getpass
import os
import sys
from urllib.parse import urlparse

import requests

HERE = os.path.dirname(os.path.abspath(__file__))
LIVE_API = "https://hungry-bird-jye4.onrender.com"
STOCK_HOST = "images.unsplash.com"
TIMEOUT = 120  # the free server can take a minute to wake up


def call(method, url, **kwargs):
    resp = requests.request(method, url, timeout=TIMEOUT, **kwargs)
    try:
        body = resp.json()
    except ValueError:
        body = {}
    if resp.status_code >= 400:
        raise RuntimeError(f"{body.get('error') or 'request failed'} (HTTP {resp.status_code})")
    return body


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--api", default=LIVE_API)
    parser.add_argument("--publish", action="store_true")
    args = parser.parse_args()
    api = args.api.rstrip("/")
    url = urlparse(api)
    if url.scheme != "https" and url.hostname not in ("localhost", "127.0.0.1"):
        sys.exit("Use an https address, so the password is not sent in the clear.")

    with open(os.path.join(HERE, "vendor_photos_to_publish.csv"), encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    username = input("Admin username: ").strip()
    password = getpass.getpass("Admin password: ")
    token = call("POST", f"{api}/api/admin/login", json={"username": username, "password": password})["token"]
    headers = {"Authorization": f"Bearer {token}"}

    done = skipped = failed = 0
    log_path = os.path.join(HERE, "photos_replaced.csv")
    for row in rows:
        name = row["vendor_name"]
        vendor_url = f"{api}/api/admin/vendors/{row['live_vendor_id']}"
        try:
            vendor = call("GET", vendor_url, headers=headers)["vendor"]
            old = vendor.get("image_url") or ""
            if vendor["name"].strip() != name.strip():
                skipped += 1
                print(f"SKIP  {name}: that id is now '{vendor['name']}'")
                continue
            if old and urlparse(old).hostname != STOCK_HOST:
                skipped += 1
                print(f"SKIP  {name}: already has its own photo")
                continue
            if not args.publish:
                done += 1
                print(f"READY {name}")
                continue
            with open(os.path.join(HERE, row["file"]), "rb") as photo:
                image_url = call("POST", f"{api}/api/admin/banners/image", headers=headers,
                                 files={"image": ("photo.jpg", photo, "image/jpeg")})["image_url"]
            is_new = not os.path.exists(log_path)
            with open(log_path, "a", encoding="utf-8", newline="") as log:
                writer = csv.writer(log)
                if is_new:
                    writer.writerow(["api", "vendor_id", "vendor_name", "old_image_url", "new_image_url"])
                writer.writerow([api, row["live_vendor_id"], name, old, image_url])
            call("PUT", vendor_url, headers=headers, json={"image_url": image_url})
            done += 1
            print(f"DONE  {name}")
        except (RuntimeError, requests.RequestException, OSError) as exc:
            failed += 1
            print(f"FAIL  {name}: {exc}")
    print(f"\n{done} {'updated' if args.publish else 'ready'}, {skipped} skipped, {failed} failed")
    if not args.publish:
        print("Nothing was changed. Add --publish to upload.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
