FROM golang:1.27 AS coreBuilder
WORKDIR /work

ARG VERSION

COPY ./go.mod ./go.sum ./
RUN go mod download && go mod verify
COPY ./ ./
RUN VERSION=${VERSION:-$(git describe)} \
    BUILD_MACHINE=$(uname -srmo) \
    BUILD_TIME=$(date) \
    GO_VERSION=$(go version) \
    CGO_ENABLED=0 go build -ldflags "-s -w -X main.version=${VERSION} -X \"main.buildMachine=${BUILD_MACHINE}\" -X \"main.buildTime=${BUILD_TIME}\" -X \"main.goVersion=${GO_VERSION}\"" -o mediaserver

FROM gcr.io/distroless/static-debian13

COPY --from=coreBuilder /work/mediaserver /usr/local/bin/mediaserver

CMD ["mediaserver"]
