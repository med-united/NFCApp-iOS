# Websocket Script for Testing

Run **websocket.py** to setup cardlink websocket mock that provides the endpoints and data required for testing.

Requirements
* python3 (version 3.12.3, test with `python3 --version`)
* python3-pip
* python3-wheel
* python3-venv

Create virtual environment and add websockets dependeny (new asyncio version 14.1, test with `pip show websockets`)

    python3 -m venv websocket-venv
    source websocket-venv/bin/active
    python3 -m pip install websockets
    python3 websocket.py

