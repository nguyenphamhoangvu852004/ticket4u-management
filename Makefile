COMPOSE_FILE := ./environment/docker-compose-dev.yaml

APP_JAR := ./ticket4u-start/target/ticket4u-start-0.0.1-SNAPSHOT.jar

LOG_DIR := ./logs
PID_DIR := ./pids

docker-start:
	docker compose -f $(COMPOSE_FILE) start

docker-up:
	docker compose -f $(COMPOSE_FILE) down
	docker compose -f $(COMPOSE_FILE) up -d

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
	nohup java -jar $(APP_JAR) --server.port=8081 > $(LOG_DIR)/app-8081.log 2>&1 & echo $$! > $(PID_DIR)/app-8081.pid
	nohup java -jar $(APP_JAR) --server.port=8082 > $(LOG_DIR)/app-8082.log 2>&1 & echo $$! > $(PID_DIR)/app-8082.pid
	nohup java -jar $(APP_JAR) --server.port=8083 > $(LOG_DIR)/app-8083.log 2>&1 & echo $$! > $(PID_DIR)/app-8083.pid

stop-instances:
	@for file in $(PID_DIR)/*.pid; do \
		if [ -f "$$file" ]; then \
			kill $$(cat "$$file") 2>/dev/null || true; \
			rm -f "$$file"; \
		fi; \
	done

deploy: docker-start build start-instances

benchmark-run:
	bash benchmark/apache-jmeter-5.6.3/bin/jmeter.sh