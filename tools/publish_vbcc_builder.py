#!/usr/bin/env python3
"""Build and publish the versioned VBCC builder image and latest.

After validating tools/Dockerfile.builder, log in with a GitHub token that has write:packages
permission, then publish the image:

    docker login ghcr.io -u bruno-frederic
    python3 tools/publish_vbcc_builder.py

To create a token, visit https://github.com/settings/tokens and select: Generate new token (classic)
Set an expiration and enable write:packages. Copy the token when it is created; GitHub only shows it
once. Enter it as the password for docker login and do not share it.

The script derives the versioned tag from the Dockerfile's two base images and also publishes latest
It asks for confirmation because existing tags will be replaced.
For a new build with unchanged base-image versions, use --revision 2 (or the next unused revision)
to publish a distinct versioned tag.

After the first publication, make the package public in its GitHub settings.
Once the image is validated, update the fixed BUILDER_IMAGE tag in src/Makefile.
The tag must be published and public before CI can use it.
"""

import argparse
from pathlib import Path
import re
import subprocess
import sys


ROOT = Path(__file__).resolve().parent.parent
DOCKERFILE = ROOT / "tools" / "Dockerfile.builder"
IMAGE = "ghcr.io/bruno-frederic/vbcc-builder"


def image_tag(dockerfile, revision):
    patterns = (
        r"^FROM\s+walkero/docker4amigavbcc:m68k-amigaos-([0-9][A-Za-z0-9._-]*)\s*$",
        r"^FROM\s+ghcr\.io/sidick/volamos:v([0-9][A-Za-z0-9._-]*)\s+AS\s+volamos\s*$",
    )
    versions = []
    for pattern in patterns:
        matches = re.findall(pattern, dockerfile, re.IGNORECASE | re.MULTILINE)
        if len(matches) != 1:
            raise ValueError("Dockerfile must contain exactly one versioned VBCC and Volamos FROM")
        versions.append(matches[0])
    tag = f"{versions[0]}-volamos-{versions[1]}"
    if revision is not None:
        tag += f"-r{revision}"
    if len(tag) > 128:
        raise ValueError("Generated Docker image tag exceeds 128 characters")
    return tag


def positive_integer(value):
    try:
        number = int(value)
    except ValueError as exc:
        raise argparse.ArgumentTypeError("revision must be a positive integer") from exc
    if number < 1:
        raise argparse.ArgumentTypeError("revision must be a positive integer")
    return number


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--revision", type=positive_integer, help="revision for a rebuilt version")
    args = parser.parse_args(argv)

    try:
        version = f"{IMAGE}:{image_tag(DOCKERFILE.read_text(encoding='utf-8'), args.revision)}"
        latest = f"{IMAGE}:latest"
        print(f"Will publish {version} and {latest}. Existing tags will be replaced.", flush=True)
        if input("Type 'publish' to continue: ").strip() != "publish":
            print("Publication cancelled.", file=sys.stderr)
            return 1
        subprocess.run(
            ["docker", "build", "--pull", "-f", str(DOCKERFILE), "-t", version, "-t", latest,
             "--label", "org.opencontainers.image.source=https://github.com/bruno-frederic/dctelnet",
             str(ROOT)],
            check=True,
        )
        subprocess.run(["docker", "push", version], check=True)
        subprocess.run(["docker", "push", latest], check=True)
    except (OSError, EOFError, ValueError, subprocess.CalledProcessError) as exc:
        print(f"Publication failed: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
