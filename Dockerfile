# python:3.15.2-slim
# CPython 3.15.2, tagged 2026-10-25 (includes CVE-2026-115557).
# Newest multi-arch index published before 2026-11-25T08:48Z.
# Newest referenced image was pushed 2026-11-24T14:06:32Z (s390x). This digest was
# still the live 3.15.2-slim tag at 2026-11-25T09:23Z.
# amd64 created 2026-11-24T04:51:26Z; arm64 created 2026-11-24T04:55:08Z.
# The tag moved 2026-11-27T23:08:32Z to
# sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e
# (riscv64 only; amd64 and arm64 are unchanged). That digest is inside the cooldown.
# No 3.15.3 exists. Python 3.16.0a2 is alpha.
FROM python:3.15.2-slim@sha256:63bb298d2b7b88f176f51b5189f54ce6535c997682ea70885d2132f5d473a8a5

WORKDIR /app

# Install system dependencies for OpenCV
RUN apt-get update && apt-get install -y \
    libgl1 \
    libglib2.0-0 \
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