# syntax=docker/dockerfile:1

# Builder version is LITERAL, not an ARG: Dependabot's `docker` ecosystem only
# parses `FROM` lines with a concrete tag, and keeping this current is the whole
# point of .github/dependabot.yml. Bump via its PR, not by hand.
FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine AS build

ARG TARGETOS
ARG TARGETARCH
ARG VERSION=dev

WORKDIR /src

# Cache module downloads separately from the source code.
COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath -ldflags "-s -w -X main.version=${VERSION}" \
    -o /out/prometheus-marstek-exporter .

FROM cgr.dev/chainguard/static:latest

COPY --from=build /out/prometheus-marstek-exporter /usr/bin/prometheus-marstek-exporter

USER 65532:65532

EXPOSE 9141

ENTRYPOINT ["/usr/bin/prometheus-marstek-exporter"]
