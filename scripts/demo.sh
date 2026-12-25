#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
PROJECT=ticket4u-demo
PID_FILE=pids/demo.pid
LOG_FILE=logs/demo.log
JAR=./ticket4u-start/target/ticket4u-start-0.0.1-SNAPSHOT.jar
COMPOSE=(docker compose --project-name "$PROJECT" -f environment/docker-compose-demo.yaml)

stop_demo() {
  # Check the process identity before using a PID that may have been reused.
  if [[ -f "$PID_FILE" ]]; then
    local pid
    pid=$(cat "$PID_FILE")
    if [[ "$pid" =~ ^[0-9]+$ ]] && [[ -r "/proc/$pid/cmdline" ]] &&
      [[ "$(readlink -f "/proc/$pid/cwd")" == "$ROOT" ]] &&
      tr '\0' ' ' < "/proc/$pid/cmdline" | grep -Fq -- '-Dticket4u.demo=true'; then
      kill "$pid"
      for ((i=0; i<30; i++)); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 1
      done
      if kill -0 "$pid" 2>/dev/null; then
        echo "Demo application did not stop (PID $pid)." >&2
        return 1
      fi
    fi
    rm -f "$PID_FILE"
  fi
  "${COMPOSE[@]}" stop
}

start_demo() {
  for cmd in java mvn docker curl make; do
    command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; return 1; }
  done
  [[ -n "${JAVA_HOME:-}" && -x "$JAVA_HOME/bin/java" ]] || {
    echo "Export JAVA_HOME to a JDK 21+ installation." >&2; return 1;
  }
  local java_version
  java_version=$("$JAVA_HOME/bin/java" -XshowSettings:properties -version 2>&1 | sed -n "s/^[[:space:]]*java.specification.version = //p")
  [[ "$java_version" =~ ^[0-9]+$ ]] && (( java_version >= 21 )) || {
    echo "JAVA_HOME must point to JDK 21 or newer." >&2; return 1;
  }
  docker info >/dev/null
  "${COMPOSE[@]}" config --quiet
  # Stop the managed full stack before resetting the separate demo project.
  make turn-off
  make build
  for port in 8081 3307 6380 9092; do
    if (echo > "/dev/tcp/127.0.0.1/$port") 2>/dev/null; then
      echo "Port $port is occupied. Stop the other application or free the port." >&2
      return 1
    fi
  done
  "${COMPOSE[@]}" down --volumes --remove-orphans
  "${COMPOSE[@]}" up -d --wait --wait-timeout 240
  # The application writes to a monthly order table.
  local month
  month=$(date +%Y%m)
  [[ "$month" =~ ^[0-9]{6}$ ]] || { echo "Invalid month." >&2; return 1; }
  local table_exists
  table_exists=$("${COMPOSE[@]}" exec -T -e MYSQL_PWD=defaultpassword mysql \
    mysql -uroot --batch --skip-column-names ticket4u \
    -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'ticket4u' AND table_name = 'ticket_order_${month}';")
  case "$table_exists" in
    1) ;;
    0)
      printf 'CREATE TABLE `ticket_order_%s` LIKE `ticket_order_202612`;\n' "$month" |
        "${COMPOSE[@]}" exec -T -e MYSQL_PWD=defaultpassword mysql mysql -uroot ticket4u
      ;;
    *) echo "Unexpected table lookup result: $table_exists" >&2; return 1 ;;
  esac
  [[ -f "$JAR" ]] || { echo "Missing $JAR" >&2; return 1; }
  mkdir -p logs pids
  nohup "$JAVA_HOME/bin/java" -Dticket4u.demo=true -jar "$JAR" --server.address=127.0.0.1 --server.port=8081 > "$LOG_FILE" 2>&1 &
  echo $! > "$PID_FILE"
  local pid=$!
  for ((i=0; i<120; i++)); do
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "Demo application exited. See $LOG_FILE" >&2
      return 1
    fi
    if curl -fsS --max-time 2 http://127.0.0.1:8081/v3/api-docs >/dev/null 2>&1; then
      echo "Demo ready: http://localhost:8081/swagger-ui/index.html"
      echo "Logs: $LOG_FILE"
      return 0
    fi
    sleep 1
  done
  echo "Demo did not become ready. See $LOG_FILE" >&2
  return 1
}

case "${1:-}" in
  start) start_demo ;;
  stop) stop_demo ;;
  *) echo "Usage: $0 start|stop" >&2; exit 2 ;;
esac
