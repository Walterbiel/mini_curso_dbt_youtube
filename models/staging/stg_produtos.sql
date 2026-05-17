-- staging/stg_produtos.sql
-- Objetivo: limpar e padronizar os dados brutos de produtos
-- Materialização: view

with source as (

    select * from {{ source('raw', 'raw_produtos') }}

),

renamed as (

    select
        -- Chaves
        produto_id,

        -- Campos de texto
        trim(nome)                          as nome_produto,
        trim(categoria)                     as categoria,

        -- Numéricos
        preco::numeric(10, 2)               as preco,
        estoque::integer                    as estoque,

        -- Booleanos
        ativo::boolean                      as ativo,

        -- Classificação por faixa de preço
        case
            when preco < 100    then 'baixo'
            when preco < 500    then 'medio'
            when preco < 1500   then 'alto'
            else                     'premium'
        end                                 as faixa_preco

    from source

)

select * from renamed
