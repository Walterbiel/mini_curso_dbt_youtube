{{ config(materialized='table') }}

with source as (
    -- source() = "vou buscar de uma tabela raw"
    select * from {{ source('raw', 'raw_clientes') }}
),

renamed as (
    select
        cliente_id,
        trim(nome)              as nome_cliente,
        lower(trim(email))      as email,
        upper(trim(estado))     as estado,
        data_cadastro::date     as data_cadastro,
        ativo::boolean          as ativo
    from source
)

select * from renamed