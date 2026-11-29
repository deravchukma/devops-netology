#!/usr/bin/env python3
import json
import time
from datetime import datetime
from pathlib import Path

def cpu_usage_percent():
    def sample():
        fields = Path("/proc/stat").read_text().splitlines()[0].split()[1:]
        values = [int(value) for value in fields]
        idle = values[3] + values[4]
        total = sum(values)
        return idle, total

    idle_1, total_1 = sample()
    time.sleep(0.1)
    idle_2, total_2 = sample()

    idle_delta = idle_2 - idle_1
    total_delta = total_2 - total_1
    if total_delta <= 0:
        return 0.0
    return round(100.0 * (total_delta - idle_delta) / total_delta, 2)

def memory_metrics():
    values = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        key, value = line.split(":", maxsplit=1)
        values[key] = int(value.strip().split()[0])

    total_kb = values["MemTotal"]
    available_kb = values["MemAvailable"]
    used_percent = round(100.0 * (total_kb - available_kb) / total_kb, 2)
    return {
        "mem_total_mb": total_kb // 1024,
        "mem_available_mb": available_kb // 1024,
        "mem_used_percent": used_percent,
    }

def network_metrics():
    receive_bytes = 0
    transmit_bytes = 0
    lines = Path("/proc/net/dev").read_text().splitlines()[2:]
    for line in lines:
        interface, data = line.split(":", maxsplit=1)
        if interface.strip() == "lo":
            continue
        fields = data.split()
        receive_bytes += int(fields[0])
        transmit_bytes += int(fields[8])
    return {
        "net_rx_bytes": receive_bytes,
        "net_tx_bytes": transmit_bytes,
    }

load1, load5, load15, *_ = Path("/proc/loadavg").read_text().split()
uptime_seconds = int(float(Path("/proc/uptime").read_text().split()[0]))

metrics = {
    "timestamp": int(time.time()),
    "cpu_load_1m": float(load1),
    "cpu_load_5m": float(load5),
    "cpu_load_15m": float(load15),
    "cpu_usage_percent": cpu_usage_percent(),
    "uptime_seconds": uptime_seconds,
    **memory_metrics(),
    **network_metrics(),
}

filename = datetime.now().strftime("%y-%m-%d-awesome-monitoring.log")
with Path("/var/log", filename).open("a", encoding="utf-8") as output:
    output.write(json.dumps(metrics, sort_keys=True) + "\n")
