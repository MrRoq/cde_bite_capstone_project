import os
import io
import boto3
import pandas as pd
from datetime import datetime, timezone
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build

SCOPES = ["https://www.googleapis.com/auth/drive.readonly"]
TOKEN_FILE = "token.json"

if os.path.exists(TOKEN_FILE):
    creds = Credentials.from_authorized_user_file(TOKEN_FILE, SCOPES)
else:
    flow = InstalledAppFlow.from_client_secrets_file("credentials.json", SCOPES)
    creds = flow.run_local_server(port=0)
    with open(TOKEN_FILE, "w") as f:
        f.write(creds.to_json())

service = build("drive", "v3", credentials=creds)

SHEETS = {
    "marketing_campaigns_promos": "18No0kWrF8gstD1WGcb0zwTT4-CR0x8tOb6kmo3y6iL0",
    "support_refunds_disputes": "1fPVsjl3U6shaO9uOIy5Bw5h8DqiHyYd9FCV09ZLQCZQ",
    "courier_shifts_incentives": "1e2XiRVJRNc3TL6L2T6Nq8SdoJVf-j5mRwXTWDHYSIsA",
    "restuarant_commission_contracts": "1LopQl0XBTDrZCekXMG0141d39EEfM0m62DJ4E4hWCMI",
}

dest_s3 = boto3.Session(profile_name="default").client("s3")
BUCKET = "cdebite-datalakehouse"

for name, file_id in SHEETS.items():
    data = service.files().export_media(fileId=file_id, mimeType="text/csv").execute()

    df = pd.read_csv(io.BytesIO(data))
    df["_source"] = "gdrive"
    df["_loaded_at"] = datetime.now(timezone.utc)

    buffer = io.BytesIO()
    df.to_parquet(buffer, engine="pyarrow", index=False)

    key = f"bronze/gdrive/{name}/{name}.parquet"
    dest_s3.put_object(Bucket=BUCKET, Key=key, Body=buffer.getvalue())
    print("uploaded:", key, len(df), "rows")