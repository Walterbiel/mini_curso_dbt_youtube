-- marts/fct_pedidos.sql
-- Fato central do pipeline: todos os pedidos enriquecidos
-- Materialização: table (tabela principal para BI e relatórios)

with pedidos as (

    select * from {{ ref('stg_pedidos') }}

),

clientes as (

    select
        cliente_id,
        nome_cliente,
        estado

    from {{ ref('dim_clientes') }}

),

produtos as (

    select
        produto_id,
        nome_produto,
        categoria,
        faixa_preco

    from {{ ref('dim_produtos') }}

),

final as (

    select
        -- Chaves
        p.pedido_id,
        p.cliente_id,
        p.produto_id,

        -- Dados do cliente (desnormalizado para facilitar consultas no BI)
        c.nome_cliente,
        c.estado,
       
        -- Dados do produto
        pr.nome_produto,
        pr.categoria,
        pr.faixa_preco,

        -- Métricas do pedido
        p.quantidade,
        p.preco_unitario,
        p.valor_total,
        p.status,
        p.is_entregue,
        p.is_cancelado,
        p.dias_para_entrega,

        -- Datas
        p.data_pedido,
        p.data_entrega,
        p.ano_pedido,
        p.mes_pedido,

        -- Receita líquida (zero se cancelado)
        case when p.is_cancelado then 0
             else p.valor_total
        end                                 as receita_liquida

    from pedidos p
    left join clientes c  using (cliente_id)
    left join produtos pr using (produto_id)

)

select * from final
