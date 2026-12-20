FROM --platform=$BUILDPLATFORM golang:1.27.5 AS builder

ARG TARGETPLATFORM
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

ARG VERSION=master

ENV GO111MODULE=on \
    CGO_ENABLED=0

LABEL org.opencontainers.image.description="Custom CoreDNS image with the filtering and blocking plugins that power PaesaDNS"

WORKDIR /go/src/app

COPY . .

RUN git clone --branch ${VERSION} --single-branch --depth 1 https://github.com/coredns/coredns.git && \
    cp plugin.cfg coredns/ && \
    cd coredns && \
    go mod tidy && \
    go get github.com/milgradesec/filter@main && \
    make GOTOOLCHAIN=local SYSTEM="GOOS=${TARGETOS} GOARCH=${TARGETARCH} GOARM=${TARGETVARIANT}" GITCOMMIT=${VERSION}

FROM gcr.io/distroless/static-debian13:nonroot

COPY --from=builder --chown=nonroot /go/src/app/coredns/coredns /coredns

USER nonroot
ENTRYPOINT ["/coredns"]
