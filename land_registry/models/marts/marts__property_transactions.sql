with staging as (
    select *
    from {{ ref('int__property_sale_history') }}
)

select 
    transaction_id,
        sale_price,
        transaction_date,
        postcode,
        property_type,
        is_new_build,
        tenure,
        paon,
        saon,
        street,
        locality,
        town_city,
        district,
        county,
        transaction_category,
        record_status,
        property_identifier,

        previous_observed_sale_date,
        previous_observed_sale_price,
        has_previous_observed_sale,
        absolute_price_change,
        percentage_price_change,
        holding_period_days


from staging