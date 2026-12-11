docker-start:
	docker compose -f ./environment/docker-compose-dev.yaml start

docker-stop:
	docker compose -f ./environment/docker-compose-dev.yaml stop

docker-reinstall:
	docker compose -f ./environment/docker-compose-dev.yaml down -v
	docker compose -f ./environment/docker-compose-dev.yaml up -d

run:
	cd ticket4u-start && mvn spring-boot:run
deploy:
	mvn clean
	mvn package
	java -jar ./ticket4u-start/target/ticket4u-start-0.0.1-SNAPSHOT.jar