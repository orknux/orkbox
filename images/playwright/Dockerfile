# orknux/orkbox-playwright: the toolchain image with Playwright and Chromium,
# for sessions that drive a real browser - open a page, click through it,
# take a screenshot, run end-to-end tests.
#
# Everything orkbox-toolchain has, plus Playwright for Node (global, so
# `npx playwright` and `require('playwright')` work anywhere) and for Python
# (`python -m playwright`, `from playwright.sync_api import ...`), both the same
# version and sharing one Chromium under /ms-playwright. Fonts for Latin, CJK
# and emoji, so a screenshot of a real page shows text rather than boxes.
#
# A session asks for it by name; it has to be on ORKBOX_DOCKER_IMAGES unless
# that is `*`:
#
#   { "image": "orknux/orkbox-playwright:latest" }
#
# Commands run as root, where Chromium's own sandbox cannot start. Playwright
# launches with chromiumSandbox: false (--no-sandbox) unless told otherwise, so
# a plain launch() works; asking for the sandbox in a session fails. The
# container is the sandbox.
#
#   docker build -t orknux/orkbox-playwright:latest images/playwright
#
# A separate image rather than part of orkbox-toolchain, so that sessions with
# no use for a browser do not pull one.

ARG BASE_IMAGE=orknux/orkbox-toolchain:latest

FROM ${BASE_IMAGE}

ARG DEBIAN_FRONTEND=noninteractive

# One version for both languages, so they agree on the browser build and a
# single Chromium serves both.
ARG PLAYWRIGHT_VERSION=1.65.2

# Shared and outside any HOME, so the browser is found whichever user, HOME
# or language runs the command. NODE_PATH lets a CommonJS script outside a
# project require the global package.
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    NODE_PATH=/usr/local/lib/node_modules

# pip overwrites npm's `playwright` command, so it is linked back to the Node
# one; Python's is `python -m playwright`. The browser is installed once, by the
# Node CLI, with the system libraries it needs.
RUN apt-get update && apt-get install -y --no-install-recommends \
        fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji fonts-liberation \
        fonts-dejavu-core fontconfig \
    && npm install -g "playwright@${PLAYWRIGHT_VERSION}" \
    && pip install --no-cache-dir --break-system-packages "playwright==${PLAYWRIGHT_VERSION}" \
    && ln -sf ../lib/node_modules/playwright/cli.js /usr/local/bin/playwright \
    && playwright install --with-deps chromium \
    && chmod -R a+rX /ms-playwright \
    && fc-cache -f \
    && rm -rf /var/lib/apt/lists/* /root/.npm \
    && npx playwright --version && python -m playwright --version
