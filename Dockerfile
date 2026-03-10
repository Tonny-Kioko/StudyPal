# ================================
# Stage 1: Builder
# ================================
FROM python:3.12-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /studypal

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    gcc \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Create virtual environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Install Python dependencies into the venv
COPY ./requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt


# ================================
# Stage 2: Runtime
# ================================
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /studypal

# Only install runtime system dependencies (no gcc/build tools)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

# Copy the virtual environment from builder (no pip/gcc bloat)
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copy project files
COPY . /studypal/

# Copy and permission the startup script
COPY ./start.sh /studypal/
RUN chmod u+x /studypal/start.sh

CMD ["/studypal/start.sh"]


# ================================
# USEFUL COMMANDS
# ================================
# Build:         docker build --no-cache -t studypal:1.0 .
# List images:   docker images
# Run:           docker run -p 8000:8000 --name studypal studypal:1.0
# Logs:          docker logs studypal
# Shell access:  docker exec -it studypal /bin/bash