FROM golang:1.23-alpine AS builder

RUN apk add --no-cache git build-base

# Wird von GitHub Actions überschrieben:
ARG SING_BOX_VERSION=v1.12.12

# Offizielles sing-box Repo
RUN git clone --depth 1 --branch ${SING_BOX_VERSION} https://github.com/SagerNet/sing-box.git /src

WORKDIR /src

# gleiche Tags wie bei dir + with_v2ray_api
ENV TAGS="with_gvisor with_quic with_dhcp with_wireguard with_utls with_acme with_clash_api with_tailscale with_v2ray_api"

RUN go build -v -trimpath -ldflags="-s -w" -tags "$TAGS" ./cmd/sing-box

FROM alpine:3.20

RUN apk add --no-cache ca-certificates tzdata

COPY --from=builder /src/sing-box /usr/local/bin/sing-box

VOLUME ["/etc/sing-box"]

ENTRYPOINT ["/usr/local/bin/sing-box"]
CMD ["-D","/var/lib/sing-box","-C","/etc/sing-box","run"]
