#!/usr/bin/env python3

import argparse
import ssl
import sys
import urllib.request
import urllib.error
from datetime import datetime

def check_application(url, cafile=None):
    print("======================================")
    print("       APPLICATION HEALTH CHECK")
    print("======================================")
    print("Time:", datetime.now().strftime("%Y-%m-%d %H:%M:%S"))
    print("URL:", url)

    try:
        request = urllib.request.Request(
            url,
            headers={"User-Agent": "ApplicationHealthChecker"}
        )

        context = ssl.create_default_context(cafile=cafile)

        with urllib.request.urlopen(
            request, timeout=10, context=context
        ) as response:
            status = response.getcode()

            if 200 <= status < 400:
                print("Status: UP")
                print("HTTP Status Code:", status)
                print("Application is responding successfully.")
                return 0

            print("Status: DOWN")
            print("HTTP Status Code:", status)
            return 1

    except urllib.error.HTTPError as error:
        print("Status: DOWN")
        print("HTTP Status Code:", error.code)
        print("Application returned an HTTP error.")
        return 1

    except (urllib.error.URLError, TimeoutError, OSError) as error:
        print("Status: DOWN")
        print("Reason:", error)
        print("Application is unavailable or not responding.")
        return 1

if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Check application availability using HTTP status codes."
    )
    parser.add_argument("url", help="Application URL")
    parser.add_argument(
        "--cafile",
        help="Optional CA certificate file for HTTPS validation"
    )
    args = parser.parse_args()

    sys.exit(check_application(args.url, args.cafile))
