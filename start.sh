#!/usr/bin/env bash
# start.sh — Start the Commsult HR System
#
# Usage:
#   ./start.sh           # build images + start all services
#   ./start.sh --no-build  # start without rebuilding images (faster restart)
#   ./start.sh --reset   # wipe database volumes + rebuild everything
#   ./start.sh --stop    # stop all containers
#   ./start.sh --logs    # tail live logs from all services

set -euo pipefail

# ── Colours ────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { printf "${CYAN}[info]${RESET}  %s\n" "$*"; }
success() { printf "${GREEN}[ok]${RESET}    %s\n" "$*"; }
warn()    { printf "${YELLOW}[warn]${RESET}  %s\n" "$*"; }
error()   { printf "${RED}[error]${RESET} %s\n" "$*" >&2; }
header()  { printf "\n${BOLD}%s${RESET}\n" "$*"; }

# ── Parse arguments ────────────────────────────────────────────────────────
NO_BUILD=false
RESET_DB=false
STOP=false
SHOW_LOGS=false

for arg in "$@"; do
  case "$arg" in
    --no-build) NO_BUILD=true ;;
    --reset)    RESET_DB=true ;;
    --stop)     STOP=true ;;
    --logs)     SHOW_LOGS=true ;;
    --help|-h)
      printf "Usage: %s [--no-build] [--reset] [--stop] [--logs]\n" "$0"
      printf "\n"
      printf "  (no flags)   Build images + start all services\n"
      printf "  --no-build   Start without rebuilding (faster if images exist)\n"
      printf "  --reset      Wipe DB volumes + full rebuild\n"
      printf "  --stop       Stop and remove all containers\n"
      printf "  --logs       Tail live logs from all services\n"
      exit 0
      ;;
    *) error "Unknown argument: $arg  (use --help for usage)"; exit 1 ;;
  esac
done

# ── Resolve project root ───────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ── Banner ─────────────────────────────────────────────────────────────────
printf "\n${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
printf "${BOLD}   Commsult HR System — Workshop Codebase${RESET}\n"
printf "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n\n"

# ── Check Docker ───────────────────────────────────────────────────────────
header "Checking prerequisites..."

if ! command -v docker &>/dev/null; then
  error "Docker not found. Install Docker Desktop from https://www.docker.com"
  exit 1
fi
success "Docker found: $(docker --version | awk '{print $3}' | tr -d ',')"

# Choose docker compose command (v2 plugin or v1 standalone)
if docker compose version &>/dev/null 2>&1; then
  DC="docker compose"
elif command -v docker-compose &>/dev/null; then
  DC="docker-compose"
else
  error "docker compose / docker-compose not found. Is Docker Desktop running?"
  exit 1
fi
success "Compose: $($DC version --short 2>/dev/null || $DC version | head -1)"

# ── --stop ─────────────────────────────────────────────────────────────────
if $STOP; then
  header "Stopping all containers..."
  $DC down
  success "All containers stopped."
  exit 0
fi

# ── --logs ─────────────────────────────────────────────────────────────────
if $SHOW_LOGS; then
  header "Tailing logs (Ctrl+C to stop)..."
  $DC logs -f
  exit 0
fi

# ── --reset ────────────────────────────────────────────────────────────────
if $RESET_DB; then
  header "Resetting — stopping containers and wiping volumes..."
  $DC down -v
  success "Volumes wiped. Will do a full rebuild."
  NO_BUILD=false
fi

# ── Port conflict check ────────────────────────────────────────────────────
header "Checking ports..."

check_port() {
  local port="$1" name="$2"
  if lsof -iTCP:"$port" -sTCP:LISTEN -t &>/dev/null 2>&1 || \
     ss -tlnp "sport = :$port" 2>/dev/null | grep -q LISTEN; then
    warn "Port $port is already in use ($name). Edit docker-compose.yml if needed."
  else
    success "Port $port free ($name)"
  fi
}

check_port 3000 "Flutter Web"
check_port 8080 "Serverpod API"
check_port 5432 "PostgreSQL"
check_port 6379 "Redis"

# ── Start services ─────────────────────────────────────────────────────────
header "Starting services..."

if $NO_BUILD; then
  info "Skipping image build (--no-build)"
  $DC up -d
else
  info "Building images (first run compiles Dart + Flutter — takes 5–10 min)..."
  printf "${YELLOW}  Tip: grab a coffee, this only happens once per code change.${RESET}\n\n"
  $DC up -d --build
fi

# ── Wait for services to become healthy ───────────────────────────────────
header "Waiting for services to be ready..."

wait_healthy() {
  local service="$1"
  local label="$2"
  local max_attempts="${3:-60}"
  local attempt=0

  printf "  %-20s " "$label..."
  while [ $attempt -lt $max_attempts ]; do
    status=$($DC ps "$service" --format '{{.Health}}' 2>/dev/null || echo "")
    if [ "$status" = "healthy" ]; then
      printf "${GREEN}ready${RESET}\n"
      return 0
    fi
    # Also accept running (for services without healthcheck)
    running=$($DC ps "$service" --format '{{.State}}' 2>/dev/null || echo "")
    if [ "$running" = "running" ] && [ -z "$status" ]; then
      printf "${GREEN}running${RESET}\n"
      return 0
    fi
    attempt=$((attempt + 1))
    sleep 3
    printf "."
  done
  printf "${RED}timeout${RESET}\n"
  warn "  $label did not become healthy in time — check: $DC logs $service"
  return 1
}

wait_healthy postgres  "PostgreSQL"      40
wait_healthy redis     "Redis"           20
wait_healthy server    "Serverpod API"   80
wait_healthy web       "Flutter Web"     20

# ── Final status ───────────────────────────────────────────────────────────
printf "\n${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
printf "${GREEN}${BOLD}  ✅ System is up!${RESET}\n"
printf "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n\n"

printf "  ${BOLD}Flutter Web app:${RESET}   ${CYAN}http://localhost:3000${RESET}\n"
printf "  ${BOLD}Serverpod API:${RESET}     ${CYAN}http://localhost:8080${RESET}\n"
printf "  ${BOLD}Insights panel:${RESET}    ${CYAN}http://localhost:8081${RESET}\n\n"

printf "  ${BOLD}Login credentials (all passwords: password123)${RESET}\n"
printf "  %-30s %s\n" "admin@commsult.id"       "Admin"
printf "  %-30s %s\n" "siti.rahayu@commsult.id" "Manager"
printf "  %-30s %s\n" "rizky@commsult.id"        "Employee"

printf "\n  ${BOLD}Useful commands:${RESET}\n"
printf "  %-30s %s\n" "./start.sh --logs"    "Tail all service logs"
printf "  %-30s %s\n" "./start.sh --stop"    "Stop all containers"
printf "  %-30s %s\n" "./start.sh --reset"   "Wipe DB + full rebuild"
printf "  %-30s %s\n" "./start.sh --no-build" "Restart without rebuilding"
printf "\n  ${BOLD}Per-service logs:${RESET}\n"
printf "  %-30s %s\n" "$DC logs -f server"   "Serverpod API logs"
printf "  %-30s %s\n" "$DC logs -f postgres" "PostgreSQL logs"
printf "  %-30s %s\n" "$DC logs -f web"      "Nginx / Flutter build logs"
printf "\n"

# ── Open browser (best-effort) ─────────────────────────────────────────────
if command -v open &>/dev/null; then          # macOS
  open "http://localhost:3000" &>/dev/null &
elif command -v xdg-open &>/dev/null; then    # Linux
  xdg-open "http://localhost:3000" &>/dev/null &
fi
