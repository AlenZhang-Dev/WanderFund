
import urllib.request
import json
import sys

def get_latest_flutter_url():
    url = "https://storage.googleapis.com/flutter_infra_release/releases/releases_macos.json"
    try:
        with urllib.request.urlopen(url) as response:
            data = json.loads(response.read().decode())
            
        base_url = "https://storage.googleapis.com/flutter_infra_release/releases"
        current_release = data.get('current_release', {})
        stable_hash = current_release.get('stable')
        
        if not stable_hash:
            print("Error: Could not find stable release hash")
            return

        # Find the release object for this hash
        for release in data.get('releases', []):
            if release.get('hash') == stable_hash:
                # Check if it is arm64 (Apple Silicon) - actually usually current_release pointers are for x64 on intel, 
                # but we need to check if there is a specific arm64 entry or if we need to look for it.
                # The 'stable' key in 'current_release' usually points to x64. 
                # Let's search for the latest stable version and then find the arm64 counterpart.
                
                version = release.get('version')
                # Now find the arm64 version of this release
                for r in data.get('releases', []):
                    if r.get('version') == version and r.get('channel') == 'stable' and 'arm64' in r.get('archive', ''):
                         print(f"{base_url}/{r['archive']}")
                         return
                
                # If no specific arm64 archive found (unlikely for new versions), fallback or print error
                print("Error: Could not find arm64 archive for latest stable version")
                return

    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    get_latest_flutter_url()
