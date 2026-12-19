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

# Run Notebook

# CELL ********************

%run NB2

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# Create Notebook

# CELL ********************

# import json

# nb_content = {
#     "nbformat": 4,
#     "nbformat_minor": 5,
#     "metadata": {
#         "language_info": {"name": "python"}
#     },
#     "cells": [
#         {
#             "cell_type": "code",
#             "source": ['print("I am NB3")'],
#             "metadata": {},
#             "outputs": [],
#             "execution_count": None
#         }
#     ]
# }

# notebookutils.notebook.create(name="NB3", content=json.dumps(nb_content))

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# Run Notebook using Notebookutils

# CELL ********************

notebookutils.notebook.run("NB2")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# declare parameter

# PARAMETERS CELL ********************

dataset = "projects"

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# Read file to get schema

# CELL ********************

project_df = spark.read\
             .format("csv")\
             .option("header", True)\
             .option("inferschema", True)\
             .load(f"Files/{dataset}.csv")

print(repr(project_df.schema))

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# Infer schema manually

# CELL ********************

from pyspark.sql.types import *

product_schema = StructType([
    StructField('project_id', IntegerType(), True), 
    StructField('project_name', StringType(), True), 
    StructField('department_id', IntegerType(), True), 
    StructField('budget', DoubleType(), True), 
    StructField('start_date', DateType(), True)])

project_df = spark.read\
             .format("csv")\
             .option("header", True)\
             .schema(product_schema)\
             .load(f"Files/{dataset}.csv")

display(project_df)


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# Store schema as JSON file in the Onelake 

# CELL ********************

import json 

json_schema = project_df.schema.json()
display(json_schema)

notebookutils.fs.put(
    "file:/lakehouse/default/Files/project_json_schema.json",
    json.dumps(json.loads(json_schema)),
    overwrite= True
)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# Read file with json schema file

# CELL ********************

import json
from pyspark.sql.types import StructField, StructType, StringType

# 1. Read the approved schema JSON from your Lakehouse config directory
schema_raw = mssparkutils.fs.head("file:/lakehouse/default/Files/project_json_schema.json")
production_schema = StructType.fromJson(json.loads(schema_raw))

# 2. (Best Practice) Add a corrupt record column to catch malformed rows safely
production_schema.add(StructField("_corrupt_record", StringType(), True))

# 3. Read all production files using the explicit schema (Single fast pass!)
df_raw = (
    spark.read.format("csv")
    .option("header", "true")
    .option("mode", "PERMISSIVE")
    .option("columnNameOfCorruptRecord", "_corrupt_record")
    .schema(production_schema)
    .load(f"Files/{dataset}.csv")
)

# 4. Separate clean data from bad/corrupt rows
df_clean = df_raw.filter("_corrupt_record IS NULL").drop("_corrupt_record")
df_quarantine = df_raw.filter("_corrupt_record IS NOT NULL")

display(df_raw)
display(df_clean)
display(df_quarantine)


# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# create temp view

# CELL ********************

df_clean.createOrReplaceTempView("product_temp_view")
display(df_clean)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# MAGIC %%sql
# MAGIC select *, now() as ts 
# MAGIC from product_temp_view

# METADATA ********************

# META {
# META   "language": "sparksql",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

pd_df = spark.sql("select *, now() as ts from product_temp_view")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# create schema and store view into table

# CELL ********************

spark.sql(
    "CREATE SCHEMA IF NOT EXISTS dp700"
)

pd_df.write.mode("overwrite").format("Delta").saveAsTable(f"dp700.{dataset}")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# ### **Using Notebook Utils for exit value of notebook**

# CELL ********************

notebookutils.notebook.exit(f"{dataset} file processed successfully!")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
