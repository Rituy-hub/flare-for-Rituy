# ===== 构建阶段 =====
<<<<<<< HEAD
FROM golang:1.26-alpine AS builder

RUN apk add --no-cache git bash gcc musl-dev upx tzdata

=======
FROM docker.m.daocloud.io/library/golang:1.26-alpine AS builder
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apk/repositories
RUN apk add --no-cache git bash gcc musl-dev tzdata
>>>>>>> f18f81627c4c8b66d93de76da10e2df9ceeeb562
ENV CGO_ENABLED=0 \
    GO111MODULE=on \
    GOPROXY=https://goproxy.cn,direct
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN go run build/build.go
ARG VERSION=dev
ARG COMMIT=unknown
ARG BUILD_DATE=unknown
RUN GOARCH=${TARGETARCH#v} go build \
    -ldflags "-w -s \
        -X 'github.com/soulteary/version-kit.Version=${VERSION}' \
        -X 'github.com/soulteary/version-kit.Commit=${COMMIT}' \
        -X 'github.com/soulteary/version-kit.BuildDate=${BUILD_DATE}'" \
    -o flare main.go
# ===== 运行阶段 =====
FROM docker.m.daocloud.io/library/alpine:3.20
ENV TZ=Asia/Shanghai
RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apk/repositories && \
    apk add --no-cache tzdata ca-certificates && \
    cp /usr/share/zoneinfo/$TZ /etc/localtime && \
    echo $TZ > /etc/timezone && \
    rm -rf /var/cache/apk/*
COPY --from=builder /app/flare /bin/flare
EXPOSE 5005
WORKDIR /app
CMD ["flare"]
