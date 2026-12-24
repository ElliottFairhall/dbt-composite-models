-- From sql_scripts/30_MODELS_DB/METADATA/V039__views_wave1/V00278__VW_NORMALIZATION_VIEW_SQL.sql
{{ config(
    enabled=var('reporting', true),
    materialized='view'
) }}

WITH MODELS AS (
    SELECT
        NM.MODEL_NAME,
        NM.MODEL_DESCRIPTION,
        NM.IS_ACTIVE,
        CONCAT(UPPER(NM.TARGET_DATABASE), '.', UPPER(NM.TARGET_SCHEMA), '.', UPPER(NM.TARGET_TABLE)) AS TARGET_FQN,
        CONCAT(UPPER(NM.SOURCE_DATABASE), '.', UPPER(NM.SOURCE_SCHEMA), '.', UPPER(NM.SOURCE_TABLE)) AS SOURCE_FQN,
        COALESCE(NULLIF(NM.PARTITION_BY_EXPRESSION, ''), '1') AS PARTITION_BY_EXPR,
        COALESCE(NULLIF(NM.ORDER_BY_EXPRESSION, ''), '1') AS ORDER_BY_EXPR,
        NULLIF(NM.SOURCE_FILTER_CONDITION, '') AS SOURCE_FILTER_CONDITION
    FROM {{ source('pub_metadata', 'normalization_model') }} AS NM
),

COLUMN_SQL AS (
    SELECT
        NMC.MODEL_NAME,
        LISTAGG(
            '    TRY_CAST('
            || COALESCE(
                CASE
                    WHEN
                        NMC.DEFAULT_EXPRESSION IS NOT NULL
                        THEN 'COALESCE(' || NMC.SOURCE_EXPRESSION || ', ' || NMC.DEFAULT_EXPRESSION || ')'
                    ELSE NMC.SOURCE_EXPRESSION
                END,
                NMC.SOURCE_EXPRESSION
            ) || ' AS ' || NMC.TARGET_DATA_TYPE || ') AS ' || NMC.COLUMN_NAME,
            ',\n'
        ) WITHIN GROUP (ORDER BY NMC.ORDINAL_POSITION, NMC.COLUMN_NAME) AS SELECT_LIST
    FROM {{ source('pub_metadata', 'normalization_model_column') }} AS NMC
    GROUP BY NMC.MODEL_NAME
)

SELECT
    M.MODEL_NAME,
    M.TARGET_FQN,
    M.SOURCE_FQN,
    M.MODEL_DESCRIPTION,
    'CREATE OR REPLACE VIEW ' || M.TARGET_FQN || ' AS' || CHR(10)
    || 'SELECT' || CHR(10)
    || COALESCE(CS.SELECT_LIST, '    /* No columns configured for this model */') || CHR(10)
    || 'FROM ' || M.SOURCE_FQN || ' SRC'
    || COALESCE(CHR(10) || 'WHERE ' || M.SOURCE_FILTER_CONDITION, '') || CHR(10)
    || 'QUALIFY ROW_NUMBER() OVER (PARTITION BY '
    || M.PARTITION_BY_EXPR
    || ' ORDER BY '
    || M.ORDER_BY_EXPR
    || ') = 1' AS VIEW_SQL
FROM MODELS AS M
LEFT JOIN COLUMN_SQL AS CS
    ON M.MODEL_NAME = CS.MODEL_NAME
WHERE M.IS_ACTIVE
