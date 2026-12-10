# worker/Dockerfile
# Build a partir de worker/:
#   docker build -t worker:1.2.3 worker/

# ---------- Build ----------
FROM golang:1.26 AS build

WORKDIR /src

# Dependências primeiro, para a camada ficar em cache até go.mod/go.sum mudarem.
COPY go.mod go.sum ./
RUN go mod download

# Código e compilação de um binário estático.
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/worker ./cmd/worker

# ---------- Runtime ----------
FROM scratch

COPY --from=build /out/worker /worker

ENTRYPOINT ["/worker"]