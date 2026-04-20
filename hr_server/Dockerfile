# Stage 1: Build — Dart SDK
# Generated files (lib/src/generated/) are already committed; no codegen needed here.
FROM dart:3.3-sdk AS build

WORKDIR /app

# Copy both packages (hr_server depends on hr_client for the shared protocol)
COPY hr_client/ hr_client/
COPY hr_server/ hr_server/

# Resolve dependencies for both packages
WORKDIR /app/hr_client
RUN dart pub get

WORKDIR /app/hr_server
RUN dart pub get

# Compile server to a native self-contained executable
RUN dart compile exe bin/main.dart -o /app/server_exe

# Stage 2: Runtime — minimal Debian image (no Dart SDK needed at runtime)
FROM debian:bookworm-slim

COPY --from=build /app/server_exe /app/server_exe
COPY hr_server/config /app/config

WORKDIR /app
EXPOSE 8080 8081

# RUNMODE is read from the environment (set in docker-compose.yml → .env)
CMD ["/app/server_exe", "--mode", "production"]
