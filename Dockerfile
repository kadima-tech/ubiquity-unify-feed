# python:3.15.3-slim
# CPython 3.15.3, tagged 2026-12-08T12:07:03Z by Hugo van Kemenade
# (same release manager as 3.15.2). python.org lists 3.15.3 as the latest
# 3.15 release (2026-12-08). Python 3.15.4 is not published: GitHub tags
# stop at v3.15.3, python.org has no 3.15.4 page, and Docker Hub has no
# 3.15.4-slim tag. CVE-2026-147483 / GHSA-3rx9-8534-c5w7 (published
# 2026-12-11) names 3.15.4 as the fix; that release is still unavailable.
# Python 3.16.0a3 is alpha.
# Index digest sha256:614f36057c9e5cc2d5e0f537d9e6986170e27bc010d05aefe969ab3e11da9f5f
# is the newest 3.15.3-slim index before 2026-12-23T08:51:00Z. amd64 was
# created 2026-12-19T03:01:22Z; Hub last_pushed amd64 and arm64 at
# 2026-12-19T05:06:19Z. The last platform of that rebuild (linux/arm/v5)
# was last_pushed 2026-12-19T08:13:54Z. The previous weekly pass recorded
# the tag update as 2026-12-19T11:10:19Z. amd64 manifest
# sha256:82b100fe5a2c095d1a0fa420414f8a0aff2703543f886fa20938c1b75aceeb20
# and arm64 manifest
# sha256:51cb33aca369fafe021071cb6e9d6f0ca0c5d3aa2eb26bf67cf5a21e6a6d535b.
# Compared with the previous pin, the only base-package changes are
# passwd and login.defs 1:4.17.4-2 -> 1:4.17.5-0+deb13u1. The image still
# ships pip 26.3. Debian trixie snapshot @1797552000 (2026-12-18).
# The current 3.15.3-slim tag
# (sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a)
# was updated 2026-12-23T14:08:36Z, after the cutoff. amd64 and arm64 are
# unchanged; that index only rebuilds riscv64 (last_pushed
# 2026-12-23T14:06:23Z). CI still ships linux/amd64 and linux/arm64 only.
FROM python:3.15.3-slim@sha256:614f36057c9e5cc2d5e0f537d9e6986170e27bc010d05aefe969ab3e11da9f5f

WORKDIR /app

# Install system dependencies for OpenCV.
# passwd and login.defs 1:4.17.5-0+deb13u1 are DSA-6714-1 for
# CVE-2026-150246 (Debian announcement 2026-12-15T21:04:30Z). The
# 2026-12-19 base image already contains those versions; the pin keeps
# the security floor. libgl1 1.7.0-1+b2 and libglib2.0-0t64
# 2.84.4-3~deb13u5 match the trixie snapshot at 2026-12-23T08:25:56Z.
RUN apt-get update && apt-get install -y \
    libgl1 \
    libglib2.0-0 \
    login.defs=1:4.17.5-0+deb13u1 \
    passwd=1:4.17.5-0+deb13u1 \
    && rm -rf /var/lib/apt/lists/*

# pip 26.3.1 (wheel PyPI 2026-12-10T06:47:33Z, sdist 2026-12-10T06:47:35Z,
# GitHub tag 26.3.1 commit 2026-12-10T05:58:18Z by Damian Shaw). Same
# author email as 26.3 (The pip developers <distutils-sig@python.org>).
# Changelog is bug fixes only. Wheel sha256
# 5a08f47025d7d2502ca1434017098ba9ad26ab253cbfde8065aa4accc0d22afb.
# Console scripts remain pip and pip3. No .pth files and no new install
# scripts. Requires Python >=3.10.
RUN pip install --no-cache-dir --upgrade pip==26.3.1

# Copy requirements first to leverage Docker cache
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY web-stream.py .

# Non-sensitive defaults (pass UNIFI_PASSWORD at runtime, not here)
ENV UNIFI_BASE_URL="http://192.168.2.135"
ENV UNIFI_USERNAME="ubnt"

# Expose port
EXPOSE 8000

# Run the application
CMD ["python", "web-stream.py"]
