## CI

## What the CI checks:
The CI checks: pytest and dbt-build. (dbt-build only build the models and dependences had changed it, it's not for all the project. To the orher parts it takes
borrow of dbt_gaby )
Pytest looks:
- all the test Python validation: test_validaciones(loader) and the test_generador
dbt_build looks:
- models
- dbt tests

## Incremental models
- fct_pagos, currently is the ones incremental models, using a unique key with movimiento_id.
- After the first run (complete), every run only merge de new rows, and re-reads the last two days.
- The filter starts two days before the latest movement date already in the table.
- fct_pagos is new and before today never had load in Databricks in the schema dbt_ci. Today run complete the table and after today run the merge 
- Wednesday of CI is green with 198 rows but in my Mac have 185 rows. No test compares fct_pagos with staging.

## What blocks a pull request: 

- Have 6 test:
- The first is to look if 9.116 you can’t over the number it warns
- Second and third is to look if 195 you can’t over the number (raw and staging)
- Four and five, its to respect a list for the columna tipo_movimiento with the configuration accepted_values (this is for claims and policies)
- The last one, its to compare the total amount of 195 which is 788.714,18, one of then you can’t over the number

## How to run the same checks locally: 

With two commands:
 python -m pytest -v inside the raiz and dbt build inside seguros/.

## Where the credentials live: 

The three secrets lives in GitHub secrets:
DATABRICKS_SERVER_HOSTNAME, DATABRICKS_HTTP_PATH y DATABRICKS_TOKEN


## The journey of a pull request
- In the Mac, I have finished my changed in the brach, then I do commit and then git push to GitHub both in the brach.
- In GitHub: I open the PR, because I need to enter the changes on main, but main have a security, is avaible if the two checks are in green, so in this moment the PR throw the CI.
- In the runner, is a new and empty machine, one machine per checks, first the checkout download the files by the repository on this computer, and then install python and the paquets. 
The runner of dbt-build, load the secrects (Databricks's token) like variable.
- Check 1: dbt-build (from runner to Databricks)
With the token, connect it to Databricks.
Build and test all the path in the schema dbt_ci, no in dbt_gaby (but only the new changes because the other part defer to dbt_gaby)
- Check 2: pytest(from other runner, different to use check1)
Run the Python tests, whitout connection
- GitHub again
Both checks in green, with this checks in green you can do merge
The merge build a new commit in main of GitHub
- Mac again
git checkout main, and then git pull, this step to take GitHub's commit to my main.
run dbt build, the changed arrive to dbt_gaby, because it the place the bussiness read



