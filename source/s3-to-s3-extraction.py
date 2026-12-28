import boto3
from datetime import datetime, timezone

courier_telemetry_s3 =  boto3.Session(profile_name="bootcamp").client("s3")
cdebite_datalake_s3 = boto3.Session(profile_name="default").client("s3")

SOURCE_BUCKET = "cde-capstone-project"
DEST_BUCKET = "cdebite-datalakehouse"
PREFIX = "cdebite/"


#print(keys)

def list_keys(client, bucket, prefix):
    fingerprints = {}
    paginator = client.get_paginator("list_objects_v2")
    for page in paginator.paginate(Bucket=bucket, Prefix=prefix):
            for obj in page.get("Contents", []):
                rel_key = obj["Key"].removeprefix(prefix)
                fingerprints[rel_key] = {
                     "Size": obj["Size"],
                     "ETag": obj["ETag"]
                }
                

    #print(keys)
    return fingerprints

source_keys = list_keys(courier_telemetry_s3, SOURCE_BUCKET, PREFIX )
dest_keys = list_keys(cdebite_datalake_s3, DEST_BUCKET, prefix="bronze/cdebite/")

""" source_relative = {k.removeprefix("cdebite/") for k in source_keys}

dest_relative = {k.removeprefix("bronze/cdebite/") for k in dest_keys} """


#print((source_keys), (dest_keys), len(source_keys - dest_keys))

#missing_rel = source_keys - dest_keys

#print(list(source_keys.items())[:2])

to_copy = {}

for rel_key, source_meta in source_keys.items():
    if rel_key not in dest_keys or dest_keys[rel_key] != source_meta:
        to_copy[rel_key] = source_meta




for rel_key, source_meta in to_copy.items():
    source_key = "cdebite/" + rel_key
    dest_key = "bronze/cdebite/" + rel_key

    obj = courier_telemetry_s3.get_object(Bucket=SOURCE_BUCKET, Key=source_key)
    data = obj["Body"].read()
    cdebite_datalake_s3.put_object(Bucket=DEST_BUCKET, Key=dest_key, Body=data)

    head = cdebite_datalake_s3.head_object(Bucket=DEST_BUCKET, Key=dest_key)
    print("source ETag:", obj["ETag"], "dest ETag:", head["ETag"])
    print("source Size:", source_meta["Size"], "dest Size:", head["ContentLength"])

    if head["ETag"] != obj["ETag"] or head["ContentLength"] != source_meta["Size"]:
        raise RuntimeError(f"Verification failed for {rel_key}")

    print("copied and verified:", dest_key)
