-- Fabric notebook source

-- METADATA ********************

-- META {
-- META   "kernel_info": {
-- META     "name": "synapse_pyspark"
-- META   },
-- META   "dependencies": {
-- META     "lakehouse": {
-- META       "default_lakehouse": "e52cedd0-48a9-4931-8b3c-56a886600b0e",
-- META       "default_lakehouse_name": "lh_dp700",
-- META       "default_lakehouse_workspace_id": "49227568-440b-459d-8812-c6538869cdef",
-- META       "known_lakehouses": [
-- META         {
-- META           "id": "e52cedd0-48a9-4931-8b3c-56a886600b0e"
-- META         }
-- META       ]
-- META     }
-- META   }
-- META }

-- CELL ********************

-- Type a Spark SQL query to get started.

CREATE OR REPLACE TABLE dp700_e004.assignments AS
SELECT * 
FROM csv.`Files/assignments.csv`;



-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

create or replace table dp700_e004.departments AS
select * 
FROM csv.`Files/departments.csv`;



-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************


create or replace table dp700_e004.employees AS
select * 
FROM csv.`Files/employees.csv`;



-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************



create or replace table dp700_e004.projects AS
select * 
FROM csv.`Files/projects.csv`;

-- METADATA ********************

-- META {
-- META   "language": "sparksql",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC projects = spark.sql("select * from dp700_e004.projects")
-- MAGIC employees = spark.sql("select * from dp700_e004.employees")
-- MAGIC assignments = spark.sql("select * from dp700_e004.assignments")
-- MAGIC departments = spark.sql("select * from dp700_e004.departments")


-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC display(projects)
-- MAGIC display(employees)
-- MAGIC display(assignments)
-- MAGIC display(departments)


-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC display(projects.count())

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC project = spark.read.format("csv")\
-- MAGIC           .option("header", "true")\
-- MAGIC           .option("inferSchema", "true")\
-- MAGIC           .load("Files/projects.csv")
-- MAGIC 
-- MAGIC project.write.format("delta").saveAsTable("dp700_e004.projects1")
-- MAGIC 


-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC project = spark.sql("select * from dp700_e004.projects1")
-- MAGIC display(project)

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC departments = spark.read.format("csv")\
-- MAGIC               .option("header", "true")\
-- MAGIC               .option("inferSchema", "true")\
-- MAGIC               .load("Files/departments.csv")
-- MAGIC 
-- MAGIC departments.write.format("delta").saveAsTable("dp700_e004.departments1")
-- MAGIC 
-- MAGIC departments1 = spark.read.format("delta").load("Tables/dp700_e004/departments1")
-- MAGIC display(departments1)

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC employees = spark.read.format("csv")\
-- MAGIC               .option("header", "true")\
-- MAGIC               .option("inferSchema", "true")\
-- MAGIC               .load("Files/employees.csv")
-- MAGIC 
-- MAGIC employees.write.format("delta").saveAsTable("dp700_e004.employees1")
-- MAGIC 
-- MAGIC employees1 = spark.read.format("delta").load("Tables/dp700_e004/employees1")
-- MAGIC display(employees1)

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC assignments = spark.read.format("csv")\
-- MAGIC               .option("header", "true")\
-- MAGIC               .option("inferSchema", "true")\
-- MAGIC               .load("Files/assignments.csv")
-- MAGIC 
-- MAGIC assignments.write.format("delta").saveAsTable("dp700_e004.assignments1")
-- MAGIC 
-- MAGIC assignments1 = spark.read.format("delta").load("Tables/dp700_e004/assignments1")
-- MAGIC display(assignments1)

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC counts =  project\
-- MAGIC     .select([project.project_id, project.project_name])\
-- MAGIC     .filter(project.budget > 200000)\
-- MAGIC     .count()
-- MAGIC 
-- MAGIC display(counts)

-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }

-- CELL ********************

-- MAGIC %%pyspark
-- MAGIC from pyspark.sql.functions import col
-- MAGIC 
-- MAGIC p = project.alias("p")
-- MAGIC d = departments1.alias("d")
-- MAGIC 
-- MAGIC p_join = p.join(
-- MAGIC                  d,
-- MAGIC                  on = ["department_id"],
-- MAGIC                  how = "left"
-- MAGIC                  )\
-- MAGIC                 .select(
-- MAGIC                     col("p.*"),
-- MAGIC                     col("d.department_name")
-- MAGIC                 )
-- MAGIC display(p_join)


-- METADATA ********************

-- META {
-- META   "language": "python",
-- META   "language_group": "synapse_pyspark"
-- META }
