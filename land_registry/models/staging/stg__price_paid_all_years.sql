with source as (
    select *
    from {{ source('land_registry', 'pp_2022') }}

    union all
    select *
    from {{ source('land_registry', 'pp_2023') }}

    union all
    select *
    from {{ source('land_registry', 'pp_2024') }}

    union all
    select *
    from {{ source('land_registry', 'pp_2025') }}

    union all
    select *
    from {{ source('land_registry', 'pp_2026') }}
),

filtered as (
    select *
    from source
    where ppd_category_type = 'A' 
),

cleaned as (
    select 
        nullif(
            trim(replace(replace(transaction_id, '{', ''), '}', '')),
            ''
        ) as transaction_id,

        sale_price,
        transaction_date,

        nullif(
            upper(regexp_replace(trim(postcode), '\\s+', ' ')),
            ''
        ) as postcode,

        property_type,
        old_new,
        free_lease,
        nullif(trim(poan), '') as paon,
        nullif(trim(soan), '') as saon,
        nullif(trim(street), '') as street,
        nullif(trim(locality), '') as locality,
        nullif(trim(town_city), '') as town_city,
        nullif(trim(district), '') as district,
        nullif(trim(county), '') as county,
        ppd_category_type,
        record_status
    from filtered 
),

decoded as (
    select
        transaction_id,
        sale_price,
        transaction_date,
        postcode,

        case property_type
            when 'D' then 'Detached'
            when 'S' then 'Semi-detached'
            when 'T' then 'Terraced'
            when 'F' then 'Flat'
            when 'O' then 'Other'
            else 'Unknown'
        end as property_type,

        case old_new
            when 'Y' then true
            when 'N' then false
            else null
        end as is_new_build,

        case free_lease
            when 'F' then 'Freehold'
            when 'L' then 'Leasehold'
            when 'U' then 'Unknown'
            else 'Unknown'
        end as tenure,

        paon,
        saon,
        street,
        locality,
        town_city,
        district,
        county,

        case ppd_category_type
            when 'A' then 'Standard'
            when 'B' then 'Additional'
            else 'Unknown'
        end as transaction_category,

        case record_status
            when 'A' then 'Added'
            when 'C' then 'Changed'
            when 'D' then 'Deleted'
            else null
        end as record_status
    from cleaned 
)

select * from decoded