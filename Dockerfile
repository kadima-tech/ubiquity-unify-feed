# python:3.15.3-slim
# CPython 3.15.3, tagged 2026-12-08T12:07:03Z by Hugo van Kemenade
# (same release manager as 3.15.2). That tag is before 2026-12-09T08:52Z.
# Linux runtime fixes checked in the 3.15.3 tree:
#   CVE-2026-16052 (published 2026-11-12T16:28:03Z) http.cookies
#   CVE-2026-124249 (published 2026-11-09T14:20:47Z) http.cookiejar
#   CVE-2026-116566 / PSF-2026-48 (published 2026-10-29T17:45:47Z) socket.getaddrinfo
#   CVE-2026-115559 (published 2026-11-10T18:39:57Z) imaplib STARTTLS
#   CVE-2026-115791 (published 2026-11-10T16:33:49Z) gzip/tarfile/zipfile CLI
#   bundled libexpat: CVE-2026-124317, CVE-2026-128241, CVE-2026-134703,
#   CVE-2026-113351, CVE-2026-115506, CVE-2026-117610, CVE-2026-118370
# CVE-2026-115557 is already in 3.15.2. CVE-2026-107784 and CVE-2026-124851
# are Windows or Android/iOS/Windows only.
# This index was updated 2026-12-08T23:11:42.667822Z.
# amd64 created 2026-12-08T22:15:23Z; arm64 created 2026-12-08T22:18:11Z.
# Debian trixie snapshot @1795392000.
# Index digest sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d
# was published 2026-12-11T14:08:46Z, before 2026-12-16T08:50Z. amd64
# (sha256:fd698d23392d9b50163cb9b688dd99d3efeffbbfcc652804bbdf881ded8bb377) and
# arm64 (sha256:e0bb595313891cad45940c52ae89d65252cc0daee5f41948a36a9af19751bf74)
# match the 2026-12-08 image. The index adds riscv64, built 2026-12-11T14:06:28Z.
# CI still ships linux/amd64 and linux/arm64 only.
# The current 3.15.3-slim tag (sha256:614f36057c9e5cc2d5e0f537d9e6986170e27bc010d05aefe969ab3e11da9f5f)
# was updated 2026-12-19T11:10:19Z, after the cutoff. That rebuild uses Debian
# snapshot @1797552000 (2026-12-18). Compared with this image, the only package
# changes are passwd and login.defs 1:4.17.4-2 -> 1:4.17.5-0+deb13u1, which this
# Dockerfile already pins. Not a named security fix beyond that pin.
# Python 3.16.0a3 is alpha. Python 3.15.4 is not published.
FROM python:3.15.3-slim@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d

WORKDIR /app

# Install system dependencies for OpenCV.
# passwd and login.defs 1:4.17.5-0+deb13u1 were seen in debian-security on
# snapshot.debian.org at 2026-12-15T21:03:59Z. That is after 2026-12-09T08:52Z.
# Taken as the Debian security upload for CVE-2026-150246 (published
# 2026-12-15T17:55:43Z). Upstream tag 4.17.5 was published 2026-12-15T12:04:11Z
# by shadow-maint/shadow. Same Debian maintainer as 4.17.4-2+deb13u1
# (Chris Hofstaedtler). passwd.postinst and login.defs.postinst are unchanged.
# uidmap is not installed. groupmems --root is removed upstream; this image
# does not call groupmems.
RUN apt-get update && apt-get install -y \
    libgl1 \
    libglib2.0-0 \
    login.defs=1:4.17.5-0+deb13u1 \
    passwd=1:4.17.5-0+deb13u1 \
    && rm -rf /var/lib/apt/lists/*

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