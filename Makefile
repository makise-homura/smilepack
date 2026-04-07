.PHONY: all

help:
	@echo "Smilepack"
	@echo
	@echo "clean - remove all build, test, coverage, frontend and Python artifacts"
	@echo "clean-build - remove build artifacts"
	@echo "clean-pyc - remove Python file artifacts"
	@echo "clean-test - remove test and coverage artifacts"
	@echo "clean-frontend - remove webpack frontend artifacts"
	@echo "lint - check style with pylint"
	@echo "test - run tests quickly with the default Python with pytest"
	@echo "test-all - run tests on every Python version with tox"
	@echo "coverage - check code coverage quickly with the default Python and pytest"
	@echo "docs - generate Sphinx HTML documentation, including API docs"
	@echo "release - package and upload a release"
	@echo "release-sign - package and upload a release with PGP sign"
	@echo "dist - package"
	@echo "install - install the package to the active Python's site-packages"
	@echo "develop - install the package for development as editable"
	@echo "babel-extract - create messages.pot translation template"
	@echo "babel-update - update .po translation files"
	@echo "babel-compile - compile .po translation files to .mo"

clean: clean-build clean-pyc clean-test clean-frontend clean-translations

clean-build:
	rm -fr build/
	rm -fr dist/
	rm -fr .eggs/
	rm -fr *.egg-info
	rm -fr *.egg

clean-pyc:
	find . -name '*.pyc' -exec rm -f {} +
	find . -name '*.pyo' -exec rm -f {} +
	find . -name '*~' -exec rm -f {} +
	find . -name '__pycache__' -exec rm -fr {} +

clean-test:
	rm -fr .tox/
	rm -f .coverage
	rm -fr htmlcov/

clean-frontend:
	npm run-script clean

clean-translations:
	rm -f smilepack/translations/*/LC_MESSAGES/*.mo

lint:
	pylint --rcfile=pylintrc smilepack

test:
	pip install -r requirements.testing.txt
	SMILEPACK_SETTINGS=smilepack.settings.Test py.test

test-all:
	tox

coverage:
	pip install -r requirements.testing.txt
	py.test --cov=smilepack --cov-report=html tests
	ls -lh htmlcov/index.html

docs:
	@echo "Docs doesn't yet exists"

release: clean
	python -m build --sdist
	twine upload
	npm run-script webpack:production
	pybabel compile -d smilepack/translations
	python -m build --wheel
	twine upload

release-sign: clean
	python -m build --sdist
	twine upload --sign
	npm run-script webpack:production
	pybabel compile -d smilepack/translations
	python -m build --wheel
	twine upload --sign

dist: clean
	python -m build --sdist
	npm run-script webpack:production
	pybabel compile -d smilepack/translations
	python -m build --wheel
	ls -l dist

install: clean
	pip install .

develop:
	npm install
	npm run-script webpack:trunk
	pip install -r requirements.development.txt
	pip install -e .
	pybabel compile -d smilepack/translations

babel-extract:
	pybabel extract \
		-F babel.cfg \
		-o messages.pot \
		--project smilepack \
		--copyright-holder andreymal \
		--version 0.2.1 \
		--msgid-bugs-address andriyano-31@mail.ru \
		smilepack

babel-update: babel-extract
	pybabel update -i messages.pot -d smilepack/translations

babel-compile:
	pybabel compile -d smilepack/translations
