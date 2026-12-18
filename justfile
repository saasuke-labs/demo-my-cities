# My Cities: build and preview commands. Run `just` to list them.

# The Gengo release this site is built with (same as .github/workflows/deploy.yml).
gengo_version := "0.0.16"

set shell := ["bash", "-euo", "pipefail", "-c"]

export PATH := justfile_directory() + "/.bin:" + env_var("PATH")

default:
    @just --list

# Install the pinned Gengo release into ./.bin (needs curl)
init:
    rm -rf .bin && mkdir -p .bin
    curl -fsSL "https://raw.githubusercontent.com/saasuke-labs/gengo/v{{gengo_version}}/install/install.sh" \
      | VERSION="{{gengo_version}}" HOME="$PWD/.gengo-home" bash
    mv .gengo-home/.local/bin/gengo .bin/gengo
    rm -rf .gengo-home
    .bin/gengo version

# Generate the site into ./dist
build:
    rm -rf dist
    gengo generate --manifest gengo.yaml --output dist --plain | grep -E '^(File|Generated|Warning)'

# Build, then serve ./dist at http://localhost:3000 with live reload
serve: build
    gengo serve --site dist --watch
