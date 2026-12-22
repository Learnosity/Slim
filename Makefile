# PHP version for lint and tests, which run in a php:<version>-cli container.
# Slim is internal and moves to new PHP versions together with the APIs that use it.
PHP_VERSION ?= 8.3
PHP_IMAGE = slim-php:$(PHP_VERSION)
RUN_PHP = docker run --rm -u "$$(id -u):$$(id -g)" -e COMPOSER_HOME=/tmp/composer -v "$(CURDIR)":/app -w /app $(PHP_IMAGE)

.PHONY: php-image composer lint test clean

php-image:
	docker build --build-arg PHP_VERSION=$(PHP_VERSION) -t $(PHP_IMAGE) docker/php-cli

composer: php-image
	$(RUN_PHP) composer update --no-interaction --no-progress

lint: php-image
	$(RUN_PHP) sh -c "find Slim tests -type f -name '*.php' -print0 | xargs -0 -n1 php -l"

test: composer
	$(RUN_PHP) vendor/bin/phpunit

clean:
	rm -rf vendor/ composer.lock .phpunit.result.cache
	-docker image rm $(PHP_IMAGE)
