import os
import pandas as pd
import json
import io
import boto3
from botocore.exceptions import ClientError
from datetime import datetime, timezone, date
from sqlalchemy import create_engine, inspect
from dotenv import load_dotenv


load_dotenv()
source_engine = create_engine(
    f"postgresql+psycopg2://{os.getenv('DB_USER')}:{os.getenv('DB_PASSWORD')}"
    f"@{os.getenv('DB_HOST')}:5432/{os.getenv('DB_NAME')}"
)

BUCKET = os.getenv("S3_BUCKET")
AWS_REGION = os.getenv("AWS_REGION", "eu-central-1")

s3 = boto3.client("s3", region_name=AWS_REGION)



schema = "cde_capstone_project"
WATERMARK_COLUMNS = {
    "users":       "updated_at",
    "restaurants": "updated_at",
    "orders":      "updated_at",
    "payments":    "updated_at",
    "couriers":    "created_at",   # no updated_at — new rows only
    "order_items": "created_at",   # no updated_at — new rows only
}

#STATE_FILE = "state.json"
STATE_KEY = "bronze/postgres/_state_/state.json"

tables = inspect(source_engine).get_table_names(schema=schema)

def load_state():
    try:
        obj = s3.get_object(Bucket=BUCKET, Key=STATE_KEY)
        text = obj["Body"].read().decode("utf-8")
        return json.loads(text)
    except ClientError as e:
        if e.response["Error"]["Code"] == "NoSuchKey":
            return {}
        raise

state = load_state()

def save_state(state):
    body = json.dumps(state, indent=2).encode("utf-8")
    s3.put_object(Bucket=BUCKET, Key=STATE_KEY, Body=body)

for table in tables:
    column = WATERMARK_COLUMNS[table]

    last_watermark = state.get(table, {}).get("watermark")

    if last_watermark is None:
        query =f"SELECT * FROM {schema}.{table}"

    else: 
        query = f"""
        SELECT *
        FROM {schema}.{table}
        WHERE {column} > %s
        ORDER BY {column}
    """
    
    df = pd.read_sql(query, 
                    source_engine, 
                    params=(last_watermark,))

    df["_source"] = "postgres"
    df["_loaded_at"] = datetime.now(timezone.utc)
    
    buffer = io.BytesIO()
    df.to_parquet(buffer, engine="pyarrow", index=False)
    parquet_bytes = buffer.getvalue()
    
    if len(df) > 0:
        new_watermark = df[column].max()
    else:
        new_watermark = last_watermark

    yyyy_mm_dd = date.today().isoformat()
    Key = (
            f"bronze/postgres/{table}"
            f"/year={yyyy_mm_dd[:4]}"
            f"/month={yyyy_mm_dd[5:7]}"
            f"/day={yyyy_mm_dd[8:10]}"
            f"/{table}.parquet"
        )

    if len(df) > 0:
        s3.put_object(Bucket=BUCKET, Key=Key, Body=parquet_bytes)

        head = s3.head_object(Bucket=BUCKET, Key=Key)
        assert head["ContentLength"] == len(parquet_bytes)

        state[table] ={
            "column": column,
            "watermark": str(new_watermark),
            "last_loaded_at": datetime.now(timezone.utc).isoformat(),
            "last_Key": Key,
            "last_row_count": len(df),
        }

        save_state(state)
        print(table, "uploaded, watermark saved:", new_watermark)
    else:
        print(table, "no new rows, skipping upload, watermark unchanged")



    

    #print(table, "old:", last_watermark, "new:", new_watermark)
    #print(table, len(df), "rows,", len(parquet_bytes), "bytes")