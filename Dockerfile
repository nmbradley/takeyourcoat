# golang:1.27-alpine
FROM golang:1.27-alpine@sha256:8a5910f31396cd4d89662f56c68b3ae31d374308270a1c3bd96672ee5ed43414 AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /takeyourcoat .

# alpine:3.23
FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
LABEL org.opencontainers.image.source="https://github.com/nmbradley/takeyourcoat" \
      org.opencontainers.image.description="Minimal self-hosted Knocknoc replacement: email-verified, time-limited IP allowlisting for anything behind Caddy" \
      org.opencontainers.image.licenses="MIT"
RUN mkdir /data && chown 65532:65532 /data
COPY --from=build /takeyourcoat /takeyourcoat
# Runs unprivileged and writes only to /data.
USER 65532:65532
VOLUME /data
EXPOSE 8080
ENTRYPOINT ["/takeyourcoat"]
