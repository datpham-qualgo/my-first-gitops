# Multi-stage build for optimized production image
FROM golang:1.22-alpine AS builder

# Install security updates
RUN apk update && apk upgrade && \
    rm -rf /var/cache/apk/*

# Set working directory
WORKDIR /app

# Copy go module files
COPY go.mod ./

# Download dependencies (none for this project, but good practice)
RUN go mod download

# Copy source code
COPY main.go ./

# Build optimized binary
RUN go build -ldflags="-s -w" -o server .

# Production stage
FROM alpine:3.19 AS production

# Install security updates and dumb-init for proper signal handling
RUN apk update && apk upgrade && \
    apk add --no-cache dumb-init && \
    rm -rf /var/cache/apk/*

# Create app user for security (non-root)
RUN addgroup -g 1001 -S appgroup && \
    adduser -S appuser -u 1001 -G appgroup

# Set working directory
WORKDIR /app

# Copy compiled binary from builder stage
COPY --from=builder --chown=appuser:appgroup /app/server ./server

# Switch to non-root user
USER appuser

# Add health check using /health endpoint
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/health || exit 1

# Expose port
EXPOSE 8080

# Use dumb-init to handle signals properly
ENTRYPOINT ["dumb-init", "--"]

# Start the application
CMD ["./server"]
