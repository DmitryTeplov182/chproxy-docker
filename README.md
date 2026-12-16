# chproxy-docker

Container image for [chproxy](https://github.com/ContentSquare/chproxy), the HTTP proxy and load balancer for ClickHouse, rebuilt from upstream source.

This is an unofficial build, not affiliated with ContentSquare. It exists because the upstream image has not been rebuilt since v1.30.0 and ships outdated base packages with known CVEs.

What is different from `contentsquareplatform/chproxy`:

- built with a current Go toolchain (`golang:*-trixie`);
- Go dependencies with known CVEs bumped (`GO_DEPS` in the `Dockerfile`); upstream tests give the same results with and without the bump;
- runtime is `debian:trixie-slim` with `apt-get upgrade` at build time and only `ca-certificates` added;
- chproxy code itself is unchanged.

## Image

```
ghcr.io/dmitryteplov182/chproxy:v1.30.0             # latest build of this chproxy version
ghcr.io/dmitryteplov182/chproxy:v1.30.0-<commit>    # immutable, use this for deployments
```

`linux/amd64` only. Usage is the same as upstream:

```
docker run -v /path/to/config.yaml:/etc/chproxy/config.yaml:ro \
  ghcr.io/dmitryteplov182/chproxy:v1.30.0 --config /etc/chproxy/config.yaml
```

## Rebuild

Every push to `main` builds and pushes the image (GitHub Actions, `.github/workflows/build.yml`). To pick up new Debian security updates without changing chproxy, run the workflow manually (`workflow_dispatch`). To move to a new chproxy release, change `CHPROXY_VERSION` in the `Dockerfile`.

## License

chproxy is MIT-licensed (© Vertamedia, ContentSquare). The build files in this repository are MIT-licensed as well, see `LICENSE`.
