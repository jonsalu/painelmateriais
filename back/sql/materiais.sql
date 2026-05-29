WITH custo_medio AS (
    SELECT
        x.cd_material,
        x.cd_estabelecimento,
        x.cd_local_estoque,
        x.vl_custo_medio,
        x.dt_mesano_referencia
    FROM (
        SELECT
            x.*,
            ROW_NUMBER() OVER (
                PARTITION BY x.cd_material, x.cd_estabelecimento
                ORDER BY x.dt_mesano_referencia DESC
            ) AS rn
        FROM (
            SELECT
                se.cd_material,
                se.cd_estabelecimento,
                se.cd_local_estoque,
                se.vl_custo_medio,
                se.dt_mesano_referencia
            FROM saldo_estoque se
            WHERE se.cd_estabelecimento = 121

            UNION ALL

            SELECT
                fc.cd_material,
                fc.cd_estabelecimento,
                fc.cd_local_estoque,
                fc.vl_custo_medio,
                fc.dt_mesano_referencia
            FROM fornecedor_mat_consignado fc
            WHERE fc.cd_estabelecimento = 121
        ) x
    ) x
    WHERE x.rn = 1
)

SELECT
    a.cd_material,
    me.cd_estabelecimento,
    me.ie_padronizado,
    a.ds_material,
    a.ds_reduzida,
    obter_valor_dominio(29, a.ie_tipo_material) AS ds_tipo_material,
    gr.ds_grupo_receita,
    a.cd_unidade_medida_compra,
    a.cd_unidade_medida_estoque,
    a.cd_unidade_medida_consumo,
    obter_desc_material(a.cd_material_estoque) AS ds_material_estoque,
    a.cd_material_estoque,
    obter_valor_dominio(91, a.ie_consignado) AS ds_consignado,
    a.ie_situacao,
    SUBSTR(obter_dados_material(a.cd_material, 'GRU'), 1, 60) AS ds_grupo,
    SUBSTR(obter_dados_material(a.cd_material, 'SUB'), 1, 60) AS ds_sub_grupo,
    SUBSTR(obter_desc_classe_mat(a.cd_classe_material), 1, 60) AS ds_classe,
    a.ie_receita AS ie_portaria_344,
    cm.vl_custo_medio,
    cm.dt_mesano_referencia AS dt_custo_medio

FROM material a

JOIN material_estab me
    ON me.cd_material = a.cd_material
   AND me.cd_estabelecimento = 121

LEFT JOIN grupo_receita gr
    ON gr.nr_sequencia = a.nr_seq_grupo_rec

LEFT JOIN custo_medio cm
    ON cm.cd_material = a.cd_material
   AND cm.cd_estabelecimento = me.cd_estabelecimento

ORDER BY a.ds_material