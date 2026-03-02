.PHONY: test test-parallel

test:
	python -m unittest discover tests/ -v

test-parallel:
	python tests/test_docus.py
