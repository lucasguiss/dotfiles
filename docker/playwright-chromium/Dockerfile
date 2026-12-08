# Playwright 1.65.3 + Chromium only (no Firefox/WebKit), shared by all agents on this machine.
# Supply chain: base image pinned by digest, Python packages pinned by version + sha256 (requirements.txt).
# Playwright has no LTS: only the latest stable gets fixes (Chromium updates every release), so to
# update, bump the version + hashes in requirements.txt, refresh the base digest, rebuild, rescan.
#
# Build:  docker build -t playwright-chromium:1.65.3 -t playwright-chromium:latest docker/playwright-chromium
# Scan:   see docker/playwright-chromium/scan.sh
#
# Use (run a script from the current dir):
#   docker run --rm --init --ipc=host -v "$PWD:/work" playwright-chromium python script.py
# Use (browser server; any client of the SAME Playwright version connects to ws://localhost:3000/):
#   docker run -d --name playwright --init --ipc=host -p 127.0.0.1:3000:3000 playwright-chromium

# python:3.13-slim-trixie
FROM python@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7

ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_ROOT_USER_ACTION=ignore

COPY requirements.txt /tmp/requirements.txt

# apt-get upgrade: pull Debian security fixes newer than the pinned base (rebuild = re-patch; rescan after).
# libatomic1: needed by the Node driver bundled in the Python package.
# pip is removed at the end: it is only needed to build, and its vendored urllib3/msgpack
# (and ensurepip's bundled setuptools) carry CVEs. Extend this image with a venv if you need pip.
RUN apt-get update \
 && apt-get upgrade -y \
 && apt-get install -y --no-install-recommends libatomic1 \
 && pip install --require-hashes --only-binary=:all: -r /tmp/requirements.txt \
 && playwright install --with-deps chromium \
 && pip uninstall -y pip \
 && rm -rf /usr/local/lib/python3.13/ensurepip /var/lib/apt/lists/* /tmp/requirements.txt \
 && useradd --create-home --uid 1000 pwuser \
 && mkdir -p /work && chown pwuser:pwuser /work

USER pwuser
WORKDIR /work
EXPOSE 3000

CMD ["playwright", "run-server", "--port", "3000", "--host", "0.0.0.0"]
