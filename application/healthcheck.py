import requests
import sys
import os

def health_check():
    try:
        port = os.getenv('PORT', 8080)
        response = requests.get(f'http://localhost:{port}/health', timeout=10)
        if response.status_code == 200:
            return True
        return False
    except:
        return False

if __name__ == '__main__':
    if health_check():
        sys.exit(0)
    else:
        sys.exit(1)
