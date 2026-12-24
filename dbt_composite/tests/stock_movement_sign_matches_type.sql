-- Stock quantities are signed: positive into stock, negative out of it. A wrongly signed feed would raise stock on
-- every sale. A warning, not a failure.
{{ config(severity='warn', enabled=(var('domains', none) is none or 'supply_chain' in var('domains'))) }}
select transaction_id, line_number, transaction_type, quantity
from {{ source('pub_supply_chain', 'fact_inventory_transaction') }}
where (transaction_type in ('Receipt', 'Production Output', 'Transfer In', 'Customer Return') and quantity < 0)
    or (transaction_type in ('Issue', 'Sale', 'Production Consumption', 'Transfer Out', 'Supplier Return', 'Write-off')
        and quantity > 0)
