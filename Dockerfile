# chproxy built from source with a current Go toolchain on a distroless base.
# The upstream image (contentsquareplatform/chproxy) has not been rebuilt since
# v1.30.0 and carries outdated OS packages.
ARG CHPROXY_VERSION=v1.30.0

FROM golang:1.27.5-trixie AS build
ARG CHPROXY_VERSION
WORKDIR /src
# Dependencies with known CVEs bumped on top of upstream go.mod
# (upstream test results are the same with and without the bump).
ARG GO_DEPS="github.com/klauspost/compress@v1.21.0 golang.org/x/crypto@v0.62.0 golang.org/x/net@v0.65.0 golang.org/x/text@v0.45.0"
RUN git clone --depth 1 --branch ${CHPROXY_VERSION} https://github.com/ContentSquare/chproxy.git . \
    && go get ${GO_DEPS} && go mod tidy \
    && CGO_ENABLED=0 go build -trimpath \
       -ldflags "-s -w -X main.buildTag=${CHPROXY_VERSION} -X main.buildRevision=$(git rev-parse HEAD)" \
       -o /chproxy .
COPY healthcheck /healthcheck-src
RUN cd /healthcheck-src && CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /healthcheck .

# static: CA certificates, tzdata, /etc/passwd; no shell or package manager.
# Root variant on purpose: a config mounted with mode 0600 must stay readable.
FROM gcr.io/distroless/static-debian13:latest
COPY --from=build /chproxy /chproxy
COPY --from=build /healthcheck /healthcheck
EXPOSE 9090
ENTRYPOINT ["/chproxy"]
CMD ["--help"]
