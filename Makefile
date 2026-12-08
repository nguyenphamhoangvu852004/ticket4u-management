docker-start:
	docker compose -f ./environment/docker-compose-dev.yaml start

docker-stop:
	docker compose -f ./environment/docker-compose-dev.yaml stop

docker-reinstall:
	docker compose -f ./environment/docker-compose-dev.yaml up -d