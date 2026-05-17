-- marts/dim_produtos.sql
-- Dimensão de produtos para análise
-- Materialização: table

with produtos as (

    select * from {{ ref('stg_produtos') }}

),

pedidos as (

    select * from {{ ref('stg_pedidos') }}

),

metricas_produto as (

    select
        produto_id,
        count(pedido_id)                                    as total_pedidos,
        sum(case when not is_cancelado then quantidade
                 else 0 end)                                as unidades_vendidas,
        sum(case when not is_cancelado then valor_total
                 else 0 end)                                as receita_total,
        round(avg(dias_para_entrega), 1)                    as media_dias_entrega

    from pedidos
    group by 1

),

final as (

    select
        p.produto_id,
        p.nome_produto,
        p.categoria,
        p.preco,
        p.estoque,
        p.ativo,
        p.faixa_preco,

        coalesce(m.total_pedidos, 0)        as total_pedidos,
        coalesce(m.unidades_vendidas, 0)    as unidades_vendidas,
        coalesce(m.receita_total, 0)        as receita_total,
        m.media_dias_entrega

    from produtos p
    left join metricas_produto m using (produto_id)

)

select * from final
