FROM docker.io/library/golang:alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build

ARG VERSION="v0.0.1-docker"
ARG GIT_HASH="0000000000000000000000000000000000000000"
WORKDIR /usr/src/app

# pre-copy/cache go.mod for pre-downloading dependencies and only redownloading them in subsequent builds if they change
COPY go.mod go.sum ./
RUN go mod download

COPY . .

# https://jerrynsh.com/3-easy-ways-to-add-version-flag-in-go/
RUN go build -v -ldflags "-X 'main.Version=${VERSION}' -X 'main.GitHash=${GIT_HASH}'" -o /usr/local/bin/app ./cmd/feedrrr/main.go

FROM scratch

COPY --from=docker.io/library/alpine@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt

COPY --from=build /usr/local/bin/app /usr/local/bin/feedrrr
COPY contrib/config.empty.yml /etc/feedrrr/config.yml
COPY contrib/passwd /etc/passwd

USER feedrrr

ENTRYPOINT ["/usr/local/bin/feedrrr"]
