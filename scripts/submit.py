import os, json, time, jwt, requests

with open(os.path.expanduser("~/private_keys/api_key.json")) as f:
    key_data = json.load(f)

now = int(time.time())
token = jwt.encode(
    {"iss": key_data["issuer_id"], "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
    key_data["key"], algorithm="ES256", headers={"kid": key_data["key_id"]}
)
headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}
APP_ID = "6762165534"

print("Waiting for build to finish processing...")
for attempt in range(30):
    builds = requests.get(
        f"https://api.appstoreconnect.apple.com/v1/builds?filter[app]={APP_ID}&sort=-uploadedDate&limit=1",
        headers=headers
    ).json()
    if not builds.get("data"):
        print(f"  Build not yet visible (attempt {attempt + 1})...")
        time.sleep(10)
        continue
    build = builds["data"][0]
    build_id = build["id"]
    state = build["attributes"].get("processingState", "UNKNOWN")
    print(f"  Build {build['attributes']['version']} (#{build_id}): {state}")
    if state == "VALID":
        break
    if state == "FAILED":
        print("Build processing failed!")
        exit(1)
    time.sleep(10)
else:
    print("Timed out")
    exit(1)

requests.patch(f"https://api.appstoreconnect.apple.com/v1/builds/{build_id}", headers=headers,
    json={"data": {"type": "builds", "id": build_id, "attributes": {"usesNonExemptEncryption": False}}})
print("Export compliance set")

versions = requests.get(f"https://api.appstoreconnect.apple.com/v1/apps/{APP_ID}/appStoreVersions", headers=headers).json()
version_id = versions["data"][0]["id"]
print(f"Version: {versions['data'][0]['attributes']['versionString']} (id: {version_id})")

requests.patch(f"https://api.appstoreconnect.apple.com/v1/appStoreVersions/{version_id}/relationships/build",
    headers=headers, json={"data": {"type": "builds", "id": build_id}})
print("Build assigned")

sub = requests.post("https://api.appstoreconnect.apple.com/v1/reviewSubmissions", headers=headers,
    json={"data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
          "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}}).json()
if "errors" in sub:
    print(f"Error: {json.dumps(sub['errors'], indent=2)}")
    exit(1)
sub_id = sub["data"]["id"]

requests.post("https://api.appstoreconnect.apple.com/v1/reviewSubmissionItems", headers=headers,
    json={"data": {"type": "reviewSubmissionItems",
          "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub_id}},
              "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})

resp = requests.patch(f"https://api.appstoreconnect.apple.com/v1/reviewSubmissions/{sub_id}", headers=headers,
    json={"data": {"type": "reviewSubmissions", "id": sub_id, "attributes": {"submitted": True}}})
print(f"Submitted for review! (status {resp.status_code})")
