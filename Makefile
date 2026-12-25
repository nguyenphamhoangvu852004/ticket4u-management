COMPOSE_FILE := ./environment/docker-compose-dev.yaml

APP_JAR := ./ticket4u-start/target/ticket4u-start-0.0.1-SNAPSHOT.jar

LOG_DIR := ./logs
PID_DIR := ./pids

.PHONY: docker-start docker-up docker-stop docker-reinstall docker-remove build \
	run-8081 run-8082 run-8083 start-instances stop-instances deploy demo demo-stop turn-on turn-off benchmark-run

docker-start:
	docker compose -f $(COMPOSE_FILE) start

docker-up:
	docker compose -f $(COMPOSE_FILE) up -d --build

docker-stop:
	docker compose -f $(COMPOSE_FILE) stop

docker-reinstall:
	docker compose -f $(COMPOSE_FILE) down -v
	docker compose -f $(COMPOSE_FILE) up -d

docker-remove:
	docker compose -f $(COMPOSE_FILE) down -v

build:
	mvn clean package

run-8081:
	java -jar $(APP_JAR) --server.port=8081

run-8082:
	java -jar $(APP_JAR) --server.port=8082

run-8083:
	java -jar $(APP_JAR) --server.port=8083

start-instances:
	mkdir -p $(LOG_DIR) $(PID_DIR)
	@for port in 8081 8082 8083; do \
		file="$(PID_DIR)/app-$$port.pid"; \
		if [ -f "$$file" ] && kill -0 "$$(cat "$$file")" 2>/dev/null; then \
			echo "App on $$port is already running."; \
			continue; \
		fi; \
		nohup java -jar $(APP_JAR) --server.address=0.0.0.0 --server.port=$$port > "$(LOG_DIR)/app-$$port.log" 2>&1 & \
		echo $$! > "$$file"; \
	done

stop-instances:
	bash scripts/stop-instances.sh

demo:
	bash scripts/demo.sh start

demo-stop:
	bash scripts/demo.sh stop

deploy:
	$(MAKE) demo-stop
	$(MAKE) stop-instances
	$(MAKE) docker-up
	$(MAKE) build
	$(MAKE) start-instances

turn-on:
	$(MAKE) demo-stop
	@test -f "$(APP_JAR)" || { echo "Missing app JAR. Run make deploy first." >&2; exit 1; }
	$(MAKE) docker-start
	$(MAKE) start-instances

turn-off:
	$(MAKE) demo-stop
	$(MAKE) stop-instances
	$(MAKE) docker-stop

benchmark-run:
	bash benchmark/apache-jmeter-5.6.3/bin/jmeter.sh
