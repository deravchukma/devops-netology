import os
import sys

import sentry_sdk

sentry_sdk.init(
    dsn=os.environ["SENTRY_DSN"],
    environment="development",
    release="netology-sentry@1.0.0",
)
event_name = sys.argv[1] if len(sys.argv) > 1 else "division_by_zero"
sentry_sdk.set_tag("homework", "10-monitoring-05-sentry")
sentry_sdk.set_context("test_event", {"name": event_name})
sentry_sdk.get_current_scope().fingerprint = [event_name]
sentry_sdk.add_breadcrumb(message="Preparing Netology test event", level="info")

if event_name == "division_by_zero":
    try:
        1 / 0
    except ZeroDivisionError:
        print(sentry_sdk.capture_exception())
else:
    print(sentry_sdk.capture_message(event_name, level="error"))

sentry_sdk.flush(timeout=10)
