-- staging/stg_pedidos.sql
-- Objetivo: limpar e padronizar os dados brutos de pedidos
-- Materialização: view

with source as (

    select * from {{ source('raw', 'raw_pedidos') }}

),

renamed as (

    select
        -- Chaves
        pedido_id,
        cliente_id,
        produto_id,

        -- Métricas
        quantidade::integer                                     as quantidade,
        preco_unitario::numeric(10, 2)                          as preco_unitario,
        (quantidade * preco_unitario)::numeric(10, 2)           as valor_total,

        -- Status
        lower(trim(status))                                     as status,

        -- Flags úteis para análise
        case when lower(trim(status)) = 'cancelado'
             then true else false
        end                                                     as is_cancelado,

        case when lower(trim(status)) = 'entregue'
             then true else false
        end                                                     as is_entregue,

        -- Datas
        data_pedido::date                                       as data_pedido,
        data_entrega::date                                      as data_entrega,

        -- Tempo de entrega em dias (nulo se ainda não entregue)
        case when data_entrega is not null
             then (data_entrega::date - data_pedido::date)
        end                                                     as dias_para_entrega,

        -- Campos de auditoria de tempo
        extract(year from data_pedido)                          as ano_pedido,
        extract(month from data_pedido)                         as mes_pedido

    from source

)

select * from renamed
