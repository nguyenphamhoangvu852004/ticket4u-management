[English](README.md) | [Tiếng Việt](docs/i18n/README_vi.md)

# Ticket4U

A ticket booking system designed to prevent negative stock under concurrent requests.

## Table of Contents

- [Key Features](#key-features)
- [Technology Stack](#technology-stack)
- [Linux prerequisites](#linux-prerequisites)
- [Run the project](#run-the-project)
  - [Manage the application](#manage-the-application)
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

## Linux prerequisites

- Git
- JDK 21+
- Maven
- Docker Engine and Docker Compose v2
- GNU Make

## Run the project

```bash
git clone https://github.com/nguyenphamhoangvu852004/ticket4u-management.git
cd ticket4u-management
make deploy
```

Nginx runs in Docker Compose as one container on port 80. The application runs as 3 instances on the host, on ports 8081, 8082, and 8083.

- Access the application through Nginx at <http://localhost>.

### Manage the application

```bash
make deploy    # Build and run the system
make turn-on   # Start the system
make turn-off  # Stop the system
```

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
