# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   },
# META   "dependencies": {
# META     "lakehouse": {
# META       "default_lakehouse": "e52cedd0-48a9-4931-8b3c-56a886600b0e",
# META       "default_lakehouse_name": "lh_dp700",
# META       "default_lakehouse_workspace_id": "49227568-440b-459d-8812-c6538869cdef",
# META       "known_lakehouses": [
# META         {
# META           "id": "e52cedd0-48a9-4931-8b3c-56a886600b0e"
# META         }
# META       ]
# META     },
# META     "environment": {}
# META   }
# META }

# CELL ********************

import json
import os 
import uuid
import random
import time
from datetime import datetime

# Settings
output_folder = "/lakehouse/default/Files/Stream_dp700/source"
max_file = 10
wait_seconds = 5

# Make sure that source folder and destination schema exist
os.makedirs(output_folder, exist_ok= True)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

for i in range(max_file):
    now = datetime.now()
    time_str = now.strftime("%Y%m%dT%H%M%SZ")

    # stimulate one temperature reading

    record = {
        "id" : str(uuid.uuid4()),
        "temperature": round(random.uniform(18.0, 30.0),2),
        "timestamp": now.isoformat()
    }

    fileaname = f"temperature_{time_str}.json"
    filepath = os.path.join(output_folder, fileaname)

    with open(filepath, "w") as f:
        json.dump(record, f)

    print(f"[{i+1}/{max_file}] wrote :{filepath} ")
    time.sleep(wait_seconds)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
