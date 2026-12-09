# python:3.15.3-slim
# CPython 3.15.3, tagged 2026-12-08T12:07:03Z by Hugo van Kemenade
# (same release manager as 3.15.2). Past the 2026-12-02T08:59Z cooldown only
# because it is the official fix for published security advisories.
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
# Versioned tag 3.15.3-slim updated 2026-12-08T23:11:42.667822Z.
# amd64 created 2026-12-08T22:15:23Z; arm64 created 2026-12-08T22:18:11Z.
# Debian trixie snapshot @1795392000, same as the previous amd64 image.
# No riscv64 in this index. Python 3.16.0a2 (tagged 2026-11-10T16:57:17Z) is alpha.
# Floating tag 3.15-slim moved 2026-12-09T02:10:51Z to
# sha256:41ffdbb4535cfbbf0217721cee1e491b961b3e72f2bd53b5504317a11f3ad381.
# Its amd64 and arm64 blobs match this image; its riscv64 blob is still 3.15.2.
FROM python:3.15.3-slim@sha256:3d798c82cc312c95993cb79b1b22b02c838fc5fa6f43beb5cffe75d067cadc4e

WORKDIR /app

# Install system dependencies for OpenCV.
# passwd and login.defs 1:4.17.4-2+deb13u1 were seen in debian-security on
# snapshot.debian.org at 2026-11-25T16:33:20Z (before 2026-12-02T08:59Z).
# Same Shadow package maintainers. The changelog only drops newuidmap/newgidmap
# pid:<fd> support; uidmap is not installed. These two packages were rebuilt
# in that upload. Maintainer scripts are unchanged.
RUN apt-get update && apt-get install -y \
    libgl1 \
    libglib2.0-0 \
    login.defs=1:4.17.4-2+deb13u1 \
    passwd=1:4.17.4-2+deb13u1 \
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