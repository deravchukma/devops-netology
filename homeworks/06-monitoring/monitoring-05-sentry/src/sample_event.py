import os

import sentry_sdk

sentry_sdk.init(dsn=os.environ["SENTRY_DSN"])


def main():
    raise Exception("This is an example Python exception")


if __name__ == "__main__":
    main()
