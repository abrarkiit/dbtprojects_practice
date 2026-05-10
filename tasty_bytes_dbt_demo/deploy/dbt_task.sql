-- Creates the executable schema object from your current Workspace files
CREATE DBT PROJECT "TASTY_BYTES_DBT_DB"."DEV"."DBT_TASTY_BYTE_PROJECTS" FROM $$snow://workspace/USER$ARSHU.PUBLIC."dbtprojects_practice"/versions/live/tasty_bytes_dbt_demo$$ DEFAULT_TARGET = 'dev' DBT_VERSION = '1.9.4'

--SHOW INTEGRATIONS

CREATE OR REPLACE TASK DBT_TASTY_BYTE_PROJECTS
    WAREHOUSE = TASTY_BYTES_DBT_WH
    SCHEDULE = 'USING CRON 0 2 * * * UTC' -- Runs daily at 2:00 AM UTC
AS
    EXECUTE DBT PROJECT DBT_TASTY_BYTE_PROJECTS
      ARGS = 'run --select raw_pos_country raw_pos_franchise raw_pos_location raw_pos_menu raw_pos_order_header raw_pos_truck';

--TASTY_BYTES_DBT_DB.DEV.DBTPROJECTS_PRACTICE' 


SHOW DBT PROJECTS IN SCHEMA TASTY_BYTES_DBT_DB.DEV;

-- To avoid issues with CREATE OR ALTER, suspend all of the tasks from root to child
-- ALTER TASK IF EXISTS ensures this file can execute on first run each time a task is added
ALTER TASK IF EXISTS run_tasty_bytes_subset SUSPEND;
ALTER TASK IF EXISTS run_tasty_bytes_full SUSPEND;

-- Builds a subset of the models run tests. This is an example of a subset that needs to be available early for business needs
CREATE OR ALTER TASK run_tasty_bytes_subset
  WAREHOUSE = tasty_bytes_dbt_wh
  SCHEDULE = '12 hours'
  AS
      execute dbt project tasty_bytes_dbt_object_gh_action args='build --select raw_customers stg_customers customers --target prod';

-- Builds all models and runs tests in DAG order, failing early if any test fails
CREATE OR ALTER TASK run_tasty_bytes_full
  WAREHOUSE = tasty_bytes_dbt_wh
  AFTER run_tasty_bytes_subset
  AS
      execute dbt project tasty_bytes_dbt_object_gh_action args='build --target prod';

-- When a task is first created or if an existing task it paused, it MUST BE RESUMED to be activated
-- The tasks must be enabled in REVERSE ORDER from child to root
ALTER TASK IF EXISTS run_tasty_bytes_full RESUME;
ALTER TASK IF EXISTS run_tasty_bytes_subset RESUME;