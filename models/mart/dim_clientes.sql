
{{ config(materialized='table') }}
-- marts/dim_clientes.sql
-- Dimensão de clientes para análise
-- Materialização: table (snapshot dos clientes com métricas agregadas)

with clientes as (

    -- ref() referencia um model DBT (não tabela raw)
    select * from {{ ref('stg_clientes') }}

),

pedidos as (

    select * from {{ ref('stg_pedidos') }}

),

metricas_cliente as (

    select
        cliente_id,
        count(pedido_id)                                    as total_pedidos,
        count(case when is_entregue then 1 end)             as pedidos_entregues,
        count(case when is_cancelado then 1 end)            as pedidos_cancelados,
        sum(case when not is_cancelado then valor_total
                 else 0 end)                                as valor_total_gasto,
        min(data_pedido)                                    as primeiro_pedido,
        max(data_pedido)                                    as ultimo_pedido,
        round(avg(case when is_entregue then dias_para_entrega end), 1)
                                                            as media_dias_entrega

    from pedidos
    group by 1

),

final as (

    select
        -- Dados do cliente
        c.cliente_id,
        c.nome_cliente,
        c.email,
        c.estado,
        c.data_cadastro,
        c.ativo,

        -- Métricas de compra
        coalesce(m.total_pedidos, 0)            as total_pedidos,
        coalesce(m.pedidos_entregues, 0)        as pedidos_entregues,
        coalesce(m.pedidos_cancelados, 0)       as pedidos_cancelados,
        coalesce(m.valor_total_gasto, 0)        as valor_total_gasto,
        m.primeiro_pedido,
        m.ultimo_pedido,
        m.media_dias_entrega

    from clientes c
    left join metricas_cliente m using (cliente_id)

)

select * from final
