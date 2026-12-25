[English](README.md) | [Tiếng Việt](docs/i18n/README_vi.md)

# Ticket4U

A ticket booking system designed to prevent negative stock under concurrent requests.

## Table of Contents

- [Key Features](#key-features)
- [Technology Stack](#technology-stack)
- [Getting started](#getting-started)
  - [Clone and check prerequisites](#clone-and-check-prerequisites)
  - [Single-instance demo](#single-instance-demo)
  - [Full stack](#full-stack--current-setup)
  - [Manage the application](#manage-the-application)
  - [Delivery plan](#delivery-plan)
- [Troubleshooting](#troubleshooting)
- [API Documentation](#api-documentation)
- [Architecture](#architecture)

## Key Features

- Ticket booking with concurrent request handling.
- Stock management using atomic Redis operations.
- Three application instances behind Nginx.
- Performance testing with JMeter and k6.

## Technology Stack

| Technology | Purpose |
|---|---|
| Java 21, Spring Boot | Backend application |
| Maven | Build and dependency management |
| MySQL | Relational data storage |
| Redis | Cache and atomic stock operations |
| Kafka | Messaging infrastructure |
| Nginx | Reverse proxy and load balancing |
| Docker Compose | Infrastructure orchestration |

## Getting started

Choose the installation mode that fits your needs. Both modes target Linux.

### Clone and check prerequisites

```bash
git clone https://github.com/nguyenphamhoangvu852004/ticket4u-management.git
cd ticket4u-management
java -version
mvn -version
docker info
docker compose version
curl --version
make --version
```

Use JDK 21 or newer. Export `JAVA_HOME` to the JDK directory and ensure Maven uses it. On Linux, if `javac` points to the installed JDK, you can derive the path with

```bash
JAVAC_PATH=$(readlink -f "$(command -v javac)")
export JAVA_HOME="$(dirname "$(dirname "$JAVAC_PATH")")"
export PATH="$JAVA_HOME/bin:$PATH"
```

Docker must be running and your user must be able to access its daemon. The first build and startup require network access to Maven repositories and container registries.

### Single-instance demo

The goal is to start a local demo with one or a few commands, then explore the booking API in Swagger UI with a guide for trying requests.

Requirements on Linux

- JDK 21+ with `JAVA_HOME` exported and `java` available on `PATH`
- Docker Engine with Docker Compose v2
- Maven, curl, Git and GNU Make
- JMeter when running the benchmark

From the repository root, run

```bash
make demo
```

This builds from source and starts one application instance with MySQL, Redis and Kafka in a separate Compose project. Each start deletes the previous demo volumes and reloads the sample data. Full-stack data is kept separate. The command stops the managed full stack before starting the demo. If an unrelated application occupies a required port, startup reports the conflict.

Open [Swagger UI](http://localhost:8081/swagger-ui/index.html). The sample ticket has ID 4 and stock 1,000. Try `GET /tickets/4`, then `GET /orders/4/1` in Swagger UI. The order endpoint changes stock each time it is called. A `true` response indicates success; `false` indicates the request did not succeed. Application logs are in `logs/demo.log`.

```bash
make turn-off
```

This stops the active stack. The Kafka broker is started with the demo. The current application source does not include a Kafka producer or consumer.

### Full stack — current setup

For running three application instances behind Nginx with monitoring and logging enabled.

Requirements on Linux

- Git, JDK 21+, Maven and GNU Make
- Docker Engine and Docker Compose v2

```bash
make deploy
```

This starts the Compose infrastructure, builds the application and launches three Java instances on ports 8081, 8082 and 8083. Nginx runs in Compose on port 80. The full-stack mode is intended to start all services every time, including MySQL, Redis with Sentinel, Kafka, monitoring and logging services.

- API explorer: <http://localhost:8081/swagger-ui/index.html#/>
- Load-balanced API: <http://localhost>
- Application logs: `logs/app-8081.log`, `logs/app-8082.log`, `logs/app-8083.log`

Full-stack tools include [Grafana](http://localhost:3000), [Prometheus](http://localhost:9090), [Kibana](http://localhost:5601) and [Kafka UI](http://localhost:8080). Grafana is configured with the initial credentials `admin` / `admin`; an existing data directory may retain other credentials.

The root URL may not show a web interface. Use Swagger UI to explore the API. The full stack uses multiple host ports and downloads container images and Maven dependencies on first setup.

### Manage the application

`make turn-on` starts the full stack after a successful deployment. `make turn-off` stops either mode. Demo data is reset on the next `make demo`. The current `make deploy` does not reset all full-stack data; MySQL uses a host bind mount. Back up that data before any manual cleanup.

```bash
make deploy    # Build and start the full stack
make turn-on   # Restart after a successful deployment
make turn-off  # Stop application instances and Compose services
```

The repository also contains `install.sh` and `t4u`. Their current startup flow needs review before use as an installer. In particular, `t4u` expects `environment/ticket_init.sql`, while the tracked SQL file is under `environment/mysql/init/`.

### Delivery plan

1. Define and verify the full-stack reset procedure.
2. Verify the Linux demo launcher on a clean Docker host.
3. Add and verify a JMeter scenario with 5,000 simultaneous users competing for 1,000 tickets.
4. Keep the full-stack setup with three application instances, Nginx and all monitoring and logging services enabled on every start. Document source builds and troubleshooting.
5. Verify both paths on clean environments. Test the synchronized booking scenario for no overselling and nonnegative stock, and document startup, health checks and reset behavior.

The synchronized JMeter scenario and full-stack reset are planned work. Resetting demo data must leave full-stack data untouched. A reset of all full-stack data on `make deploy` is planned and is not implemented. Only stop processes and services managed by Ticket4U. If an unrelated application occupies a port, report the conflict and leave that application running.

### Troubleshooting

- If startup reports a port conflict, free the reported port and retry. Demo uses 8081, 3307, 6380 and 9092. Full stack also uses 80, 8082, 8083 and the monitoring ports defined in `environment/docker-compose-dev.yaml`.
- If Docker reports permission denied, check that the daemon is running and `docker info` works for your user.
- If Maven or Java fails, compare `java -version`, `mvn -version` and `JAVA_HOME`.
- If Swagger UI does not open, inspect `logs/demo.log` or `logs/app-8081.log` and check `curl -f http://localhost:8081/v3/api-docs`.

Inspect demo services and logs from the repository root

```bash
docker compose -p ticket4u-demo -f environment/docker-compose-demo.yaml ps
docker compose -p ticket4u-demo -f environment/docker-compose-demo.yaml logs --tail=100 mysql redis kafka
```

Check the demo stock directly in MySQL

```bash
docker compose -p ticket4u-demo -f environment/docker-compose-demo.yaml exec -T \
  -e MYSQL_PWD=defaultpassword mysql mysql -uroot ticket4u \
  -e "SELECT id, stock_initial, stock_available FROM ticket_item WHERE id = 4;"
```

### JMeter walkthrough

Install JMeter before running the test. Open JMeter, select **File → Open**, and choose `benchmark/test_plan_api_performance.jmx`. The existing plan is configured for 10,000 threads with a 20-second ramp-up. The planned demo scenario will synchronize 5,000 users against stock of 1,000 tickets. The current file sends `GET /tickets/2` and does not place orders. For the demo, set the HTTP port to 8081 and the path to `/tickets/4` if exploring the read request. Review the thread count before running locally. Start with a small thread count to verify the setup. Use the MySQL query above to check the remaining stock. The synchronized scenario still needs to be implemented and verified.

## API Documentation

Explore the API and try requests in [Swagger UI](http://localhost:8081/swagger-ui/index.html#/) after starting the application.

## Architecture

<img width="395" height="539" alt="Ticket4U architecture diagram" src="https://github.com/user-attachments/assets/ba74bbf2-da20-44b2-8eaa-0f6462922f4b" />

| Module | Responsibility |
|---|---|
| `ticket4u-controller` | Receives HTTP requests and returns responses. |
| `ticket4u-application` | Coordinates use cases and transactions. |
| `ticket4u-domain` | Contains the domain model and business rules. |
| `ticket4u-infrastructure` | Integrates storage, caching, and external systems. |
| `ticket4u-start` | Configures and launches Spring Boot. |

This project redesigns [ticket4u-deprecated](https://github.com/nguyenphamhoangvu852004/ticket4u), with a focus on data consistency under concurrent requests.
