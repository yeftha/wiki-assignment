FROM docker:24-dind

# Install tools
RUN apk add --no-cache bash curl git python3 py3-pip shadow

# Install k3d and helm
RUN curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
RUN curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Create non-root user
RUN useradd -m -s /bin/bash wikiuser

# Set working directory
WORKDIR /workspace

COPY wiki-service ./wiki-service
COPY wiki-chart ./wiki-chart
# Entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Switch to non-root user
USER wikiuser

# Preload Docker images for FastAPI
RUN docker build -t wiki-service ./wiki-service

ENTRYPOINT ["/entrypoint.sh"]
