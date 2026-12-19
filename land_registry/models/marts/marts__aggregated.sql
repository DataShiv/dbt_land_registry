with sales_history as (

    select
        transaction_date,
        district,
        property_type,
        tenure,
        is_new_build,
        sale_price
    from {{ ref('int__property_sale_history') }}

),

prepared as (

    select
        cast(date_trunc('month', transaction_date) as date) as transaction_month,
        coalesce(nullif(trim(district), ''), 'Unknown') as district,
        coalesce(property_type, 'Unknown') as property_type,
        coalesce(tenure, 'Unknown') as tenure,
        coalesce(is_new_build, false) as is_new_build,
        cast(sale_price as double) as sale_price
    from sales_history
    where transaction_date is not null
      and sale_price is not null

),

aggregated as (

    select
        transaction_month,
        district,
        property_type,
        tenure,
        is_new_build,

        count(*) as transaction_count,
        sum(sale_price) as total_sale_volume
    from prepared
    group by
        transaction_month,
        district,
        property_type,
        tenure,
        is_new_build

)

select *
from aggregated