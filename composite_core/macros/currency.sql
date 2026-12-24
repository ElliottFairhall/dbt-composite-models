{#- Converting amounts to the reporting currency (var reporting_currency, default USD).

    Reports join fact_fx_rate_daily for the rate on a date, then multiply:

      {{ fx_join('fx', 'b.FUNCTIONAL_CURRENCY_CODE', 'b.PERIOD_END_DATE', 'Closing') }}
      ... b.CLOSING_BALANCE * {{ fx_rate('fx', 'b.FUNCTIONAL_CURRENCY_CODE') }}

    Balances convert at the Closing rate, income and expense at the Average rate (IAS 21). The rate is
    1 when the amount is already in the reporting currency, and NULL when no rate of that type was
    loaded for the currency, so a missing rate shows as an empty converted amount, never as a wrong one.
-#}

{% macro reporting_currency() -%}
  '{{ var('reporting_currency', 'USD') }}'
{%- endmacro %}

{% macro fx_join(alias, currency, on_date, rate_type) -%}
LEFT JOIN {{ pub('fact_fx_rate_daily') }} AS {{ alias }}
    ON {{ alias }}.FROM_CURRENCY_CODE = {{ currency }}
    AND {{ alias }}.TO_CURRENCY_CODE = {{ reporting_currency() }}
    AND {{ alias }}.RATE_TYPE = '{{ rate_type }}'
    AND {{ alias }}.RATE_DATE = {{ on_date }}
{%- endmacro %}

{% macro fx_rate(alias, currency) -%}
CASE WHEN {{ currency }} = {{ reporting_currency() }} THEN 1 ELSE {{ alias }}.EXCHANGE_RATE END
{%- endmacro %}

{#- Order lines in the reporting currency, at the Average rate of the day of the order, as the accounting
    reports convert income. SALES_AMOUNT is the line before tax, and LINE_PROFIT_AMOUNT and the margin are
    measured on it. FX_RATE converts other amounts of the same line, such as a promotion's discount.
    A line with no currency is taken to be in the reporting currency; a foreign one with no rate has empty
    amounts.
-#}
{% macro sales_lines(relation) -%}
  (select priced.* replace (
      line_total_amount * fx_rate as line_total_amount,
      line_tax_amount * fx_rate as line_tax_amount,
      line_discount_amount * fx_rate as line_discount_amount,
      line_cost_amount * fx_rate as line_cost_amount,
      (line_total_amount - coalesce(line_tax_amount, 0) - line_cost_amount) * fx_rate as line_profit_amount,
      100 * (line_total_amount - coalesce(line_tax_amount, 0) - line_cost_amount)
        / nullif(line_total_amount - coalesce(line_tax_amount, 0), 0) as line_profit_margin_pct,
      unit_price * fx_rate as unit_price,
      order_total_amount * fx_rate as order_total_amount,
      order_tax_amount * fx_rate as order_tax_amount,
      order_tip_amount * fx_rate as order_tip_amount,
      refund_amount * fx_rate as refund_amount
    ),
    (line_total_amount - coalesce(line_tax_amount, 0)) * fx_rate as sales_amount
   from (
      select line.*,
        case when coalesce(line.currency_code, {{ reporting_currency() }}) = {{ reporting_currency() }} then 1
             else fx.exchange_rate end as fx_rate
      from {{ relation }} as line
      left join {{ pub('fact_fx_rate_daily') }} as fx
        on fx.from_currency_code = line.currency_code
        and fx.to_currency_code = {{ reporting_currency() }}
        and fx.rate_type = 'Average'
        and fx.rate_date = cast(line.order_timestamp as date)
   ) as priced)
{%- endmacro %}
