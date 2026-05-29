# ─── Download preprocessed OSRM data from GitHub Release ─────────────────────
# No heavy processing here — Railway just downloads and serves.
# Preprocessing happens ONCE in GitHub Actions (.github/workflows/preprocess.yml)

FROM debian:bookworm-slim AS downloader

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /data

# Download the preprocessed archive from GitHub Release
RUN curl -L -o india-osrm-mld.tar.gz \
    https://github.com/yashsinghparihar511-rgb/osrm-india/releases/download/india-osrm-latest/india-osrm-mld.tar.gz \
    && tar -xzf india-osrm-mld.tar.gz \
    && rm india-osrm-mld.tar.gz


# ─── Lean runtime image ───────────────────────────────────────────────────────
FROM osrm/osrm-backend:v5.25.0

COPY --from=downloader /data /data

EXPOSE 5000

CMD ["osrm-routed", \
     "--algorithm", "mld", \
     "--max-table-size", "10000", \
     "--max-matching-size", "5000", \
     "/data/india.osrm"]
