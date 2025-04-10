# Websocket Script for Testing

Run **websocket.py** to setup cardlink websocket mock that provides the endpoints and data required for testing.

Requirements
* python3 (version 3.12.3 or higher, test with `python3 --version` | `py.exe --version`)
* python3-pip
* python3-wheel
* python3-venv

Create virtual environment and add websockets dependeny (new asyncio version 14.1, test with `pip show websockets`)

Linux

    python3 -m venv venv
    source venv/bin/activate
    python3 -m pip install websockets
    python3 websocket.py
    
Windows

    py.exe -m venv venv
    .\venv\Scripts\activate
    py.exe -m pip install websockets
    websocket.py