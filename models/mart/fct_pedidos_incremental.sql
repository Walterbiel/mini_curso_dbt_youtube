-- marts/fct_pedidos_incremental.sql
-- Versão incremental da tabela de fatos
-- Usar quando a tabela for muito grande (milhões de linhas)
-- Incremental: só processa registros novos/alterados a cada execução

{{
    config(
        materialized='incremental',
        unique_key='pedido_id',
        on_schema_change='fail'
    )
}}

with pedidos as (

    select * from {{ ref('stg_pedidos') }}

    -- Este bloco é o coração do incremental:
    -- na primeira execução, traz TUDO
    -- nas seguintes, só o que é novo (criado/alterado após o último run)
    {% if is_incremental() %}
        where data_pedido > (
            select max(data_pedido) from {{ this }}
        )
    {% endif %}

),

clientes as (

    select cliente_id, nome_cliente,estado
    from {{ ref('dim_clientes') }}

),

produtos as (

    select produto_id, nome_produto, categoria, faixa_preco
    from {{ ref('dim_produtos') }}

),

final as (

    select
        p.pedido_id,
        p.cliente_id,
        p.produto_id,
        c.nome_cliente,
        c.estado,
        pr.nome_produto,
        pr.categoria,
        pr.faixa_preco,
        p.quantidade,
        p.preco_unitario,
        p.valor_total,
        p.status,
        p.is_entregue,
        p.is_cancelado,
        p.dias_para_entrega,
        p.data_pedido,
        p.data_entrega,
        p.ano_pedido,
        p.mes_pedido,
        case when p.is_cancelado then 0 else p.valor_total end as receita_liquida

    from pedidos p
    left join clientes c  using (cliente_id)
    left join produtos pr using (produto_id)

)

select * from final
