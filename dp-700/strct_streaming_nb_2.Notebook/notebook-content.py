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
# META     }
# META   }
# META }

# MARKDOWN ********************

# ## **Read Streaming Data**


# CELL ********************

from pyspark.sql.types import StringType, StructType, TimestampType, DoubleType
import os
import json
import pyspark.sql.functions as F
import time

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

schema_format = StructType()\
                .add("id" , StringType())\
                .add("temperature", DoubleType() )\
                .add("timestamp", TimestampType())

source_path = "Files/Stream_dp700/source"
checkpoint_path = "Files/Stream_dp700/checkpoint"
schema_name = "Stream_dp700"
table_name = "temperature_stream"

Streaming_df = spark.readStream\
                .schema(schema_format)\
                .option("maxfilrpertrigger", 1)\
                .json(source_path)


modified_df = Streaming_df.withColumn("proccessed_ts", F.current_timestamp())

modified_df.writeStream\
.format("delta")\
.outputMode("append")\
.option("checkpointLocation", checkpoint_path)\
.start(f"Tables/{schema_name}/{table_name}")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
