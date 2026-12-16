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
    where ppd_category_type = "A"
)

select * from filtered