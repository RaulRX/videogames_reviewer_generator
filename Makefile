SHELL := /bin/bash

PYTHON_VERSION := 3.11.9
VENV := videogames-ve
PYTHON := $(VENV)/Scripts/python
KERNEL_NAME := videogames-reviewer
NOTEBOOK := notebook/Ejercicio_2_resuelto.ipynb
export XDG_CACHE_HOME := $(CURDIR)/.cache
export MPLCONFIGDIR := $(CURDIR)/.matplotlib-cache

.PHONY: help setup venv sync kernel check notebook clean

help:
	@echo "Comandos disponibles:"
	@echo "  make setup    Crea el entorno completo y registra el kernel de Jupyter"
	@echo "  make check    Verifica imports y versiones principales"
	@echo "  make notebook Abre JupyterLab con el entorno del proyecto"
	@echo "  make clean    Elimina el entorno virtual"

setup: venv sync kernel check
	@echo "Entorno listo. Usa el kernel '$(KERNEL_NAME)' en $(NOTEBOOK)."

venv:
	@test -d "$(VENV)" || python -m venv "$(VENV)"

sync: venv
	@mkdir -p "$(MPLCONFIGDIR)" "$(XDG_CACHE_HOME)"
	@$(PYTHON) -m pip install --upgrade pip
	@$(PYTHON) -m pip install -r requirements.txt

kernel:
	@$(PYTHON) -m ipykernel install --user --name "$(KERNEL_NAME)" --display-name "Python ($(KERNEL_NAME))"

check:
	@mkdir -p "$(MPLCONFIGDIR)" "$(XDG_CACHE_HOME)"
	@$(PYTHON) -c 'import importlib, platform; from importlib.metadata import version; importlib.import_module("google.genai"); importlib.import_module("langchain"); importlib.import_module("langchain_community"); importlib.import_module("langchain_core"); importlib.import_module("langchain_google_genai"); importlib.import_module("langchain_text_splitters"); importlib.import_module("langgraph"); importlib.import_module("pypdf"); importlib.import_module("dotenv"); packages = {"Python": platform.python_version(), "google-genai": version("google-genai"), "langchain": version("langchain"), "langchain-community": version("langchain-community"), "langchain-core": version("langchain-core"), "langchain-google-genai": version("langchain-google-genai"), "langchain-text-splitters": version("langchain-text-splitters"), "langgraph": version("langgraph"), "pypdf": version("pypdf"), "python-dotenv": version("python-dotenv"), "ipykernel": version("ipykernel")}; [print(f"{name}: {pkg_version}") for name, pkg_version in packages.items()]'

notebook:
	@$(PYTHON) -m jupyter lab $(NOTEBOOK)

clean:
	@rm -rf "$(VENV)"
