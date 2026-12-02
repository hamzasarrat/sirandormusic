#!/usr/bin/env python3
"""Scrive source.json per SideStore/AltStore con l'ultima build.
uso: make_source.py <build> <ipa> <output>"""
import datetime
import json
import os
import sys

build, ipa, out = sys.argv[1], sys.argv[2], sys.argv[3]
repo = os.environ.get("GITHUB_REPOSITORY", "hamzasarrat/sirandormusic")
raw = f"https://raw.githubusercontent.com/{repo}/sidestore"
version = f"1.0.{build}"

source = {
    "name": "SirAndorMusic (privata)",
    "identifier": "io.github.hamzasarrat.sirandormusic.source",
    "subtitle": "Sveglia con una canzone a caso dalla tua playlist Spotify",
    "iconURL": f"{raw}/icon.png",
    "tintColor": "#FF8A4C",
    "apps": [
        {
            "name": "SirAndorMusic",
            "bundleIdentifier": "io.github.hamzasarrat.sirandormusic",
            "developerName": "SirAndor",
            "subtitle": "Sveglia Spotify",
            "localizedDescription": "Ogni mattina una canzone a caso dalla tua playlist Spotify.",
            "iconURL": f"{raw}/icon.png",
            "tintColor": "#FF8A4C",
            "category": "utilities",
            "versions": [
                {
                    "version": version,
                    "buildVersion": build,
                    "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "localizedDescription": f"Build automatica {version}",
                    "downloadURL": f"https://github.com/{repo}/releases/download/v{version}/SirAndorMusic.ipa",
                    "size": os.path.getsize(ipa),
                    "minOSVersion": "26.0",
                }
            ],
            "appPermissions": {"entitlements": [], "privacy": {}},
        }
    ],
    "news": [],
}
with open(out, "w") as f:
    json.dump(source, f, indent=2, ensure_ascii=False)
print(f"source.json per {version}")
