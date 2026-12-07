FROM docker.io/library/golang:alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS build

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

COPY --from=docker.io/library/alpine@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt

COPY --from=build /usr/local/bin/app /usr/local/bin/feedrrr
COPY contrib/config.empty.yml /etc/feedrrr/config.yml
COPY contrib/passwd /etc/passwd

USER feedrrr

ENTRYPOINT ["/usr/local/bin/feedrrr"]
