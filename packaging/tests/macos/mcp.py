#!/usr/bin/env python3
"""Calls triib's tools as another program does, through triib --mcp.

    mcp.py TRIIB NAME TOOL [ARGUMENTS]

TRIIB is the program, NAME the name to give, which triib's settings must
allow, and ARGUMENTS the tool's, as JSON. Prints what the tool answers;
fails when the tool does.
"""

import json
import subprocess
import sys

triib, name, tool = sys.argv[1:4]
arguments = json.loads(sys.argv[4]) if len(sys.argv) > 4 else {}
server = subprocess.Popen(
    [triib, "--mcp"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True
)


def send(message):
    server.stdin.write(json.dumps({"jsonrpc": "2.0", **message}) + "\n")
    server.stdin.flush()


def answer(number):
    for line in server.stdout:
        message = json.loads(line)
        if message.get("id") == number:
            return message
    sys.exit("triib --mcp closed without an answer")


client = {"name": name, "version": "1"}
send(
    {
        "id": 1,
        "method": "initialize",
        "params": {
            "protocolVersion": "2025-06-18",
            "capabilities": {},
            "clientInfo": client,
        },
    }
)
answer(1)
send({"method": "notifications/initialized"})
send({"id": 2, "method": "tools/call", "params": {"name": tool, "arguments": arguments}})
message = answer(2)
server.stdin.close()
server.wait(timeout=20)
result = message.get("result", {})
print(json.dumps(result.get("structuredContent") or result.get("content") or message))
sys.exit(1 if "error" in message or result.get("isError") else 0)
