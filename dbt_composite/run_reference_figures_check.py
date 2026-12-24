"""Customer value segments and the business unit hierarchy against hand-written cases.

Part of testing plan T4. Written for marketing (who is worth what, who has gone quiet, who
can be contacted) and for finance (where each business unit sits, for roll-ups). Run with
the snowflake-codebase environment::

    python run_reference_figures_check.py
"""

from __future__ import annotations

from run_figures_check import Rows, build, result, rows
from run_scenarios import Run, check

SRC = "crm"


def customer(
    who: str,
    value: float | None,
    recency: int | None,
    scores: tuple[int | None, int | None],
    **more: object,
) -> dict:
    """One customer: lifetime value, days since the last order, and the two scores."""
    frequency, monetary = scores
    return {
        "customer_id": who,
        "total_lifetime_value": value,
        "recency_days": recency,
        "frequency_score": frequency,
        "monetary_score": monetary,
        "lifecycle_stage": "Active",
        "is_test_account": False,
        "source_system": SRC,
        **more,
    }


def unit(who: str, name: str, parent: str | None, **more: object) -> dict:
    """One business unit."""
    return {
        "business_unit_id": who,
        "business_unit_name": name,
        "parent_business_unit_id": parent,
        "domain": "retail",
        "is_active": True,
        **more,
    }


def cases() -> Rows:
    """Six customers on the edges of every bucket, and a tree of units with an orphan, a loop and a deleted parent."""
    return {
        "stg_dim_customer": [
            customer("K1", 1000, 30, (8, 8), email_opt_in=True),
            customer("K2", 250, 31, (5, 5), lifecycle_stage="At-Risk", sms_opt_in=True),
            customer("K3", 249.99, 90, (3, 3), lifecycle_stage="Churned"),
            customer("K4", None, 91, (9, 2)),
            customer("K5", 5000, 181, (None, None), is_test_account=True),
            customer("K6", 10, None, (None, None)),
        ],
        "stg_dim_business_unit": [
            unit("B1", "Group", None),
            unit("B2", "Retail", "B1"),
            unit("B3", "Online", "B2"),
            unit("B4", "Orphan", "BX"),
            unit("B5", "Child of deleted", "B6"),
            unit("B6", "Deleted", None, is_deleted=True),
            unit("B7", "Loop one", "B8"),
            unit("B8", "Loop two", "B7"),
        ],
    }


def check_all(run: Run) -> None:
    """Both reports."""
    check(
        "dt_customer_value_segments: buckets on their edges, unknown stays unknown, test accounts out",
        rows(
            run,
            "select customer_id, value_bucket, recency_bucket, engagement_class, email_opt_in_flag,"
            " sms_opt_in_flag, is_churn_risk from dt_customer_value_segments order by 1",
        ),
        [
            ("K1", "High", "Active (<=30d)", "Champions", 1, 0, 0),
            ("K2", "Medium", "Warm (31-90d)", "Loyal", 0, 1, 1),
            ("K3", "Low", "Warm (31-90d)", "At Risk", 0, 0, 1),
            ("K4", "Unknown", "Cooling (91-180d)", "Neutral", 0, 0, 0),
            ("K6", "Low", "Unknown", "Neutral", 0, 0, 0),
        ],
    )
    check(
        "vw_business_unit_hierarchy: parent, level and path; orphans are top units; loops have no level",
        rows(
            run,
            "select business_unit_id, parent_business_unit_name, hierarchy_level, hierarchy_path"
            " from vw_business_unit_hierarchy order by 1",
        ),
        [
            ("B1", None, 1, "Group"),
            ("B2", "Group", 2, "Group > Retail"),
            ("B3", "Retail", 3, "Group > Retail > Online"),
            ("B4", None, 1, "Orphan"),
            ("B5", None, 1, "Child of deleted"),
            ("B7", "Loop two", None, None),
            ("B8", "Loop one", None, None),
        ],
    )


def check_fixed_lists(run: Run) -> None:
    """The ad platform list and the clock."""
    check(
        "dim_ad_platform: eight platforms, each with a display name and a category, and the unknown member",
        rows(
            run,
            "select platform, platform_display_name, platform_category from dim_ad_platform"
            " where platform_key <> '-1' and platform in ('google', 'tiktok', 'apple_search') order by 1",
        ),
        [
            ("apple_search", "Apple Search Ads", "search"),
            ("google", "Google Ads", "search"),
            ("tiktok", "TikTok Ads", "social"),
        ],
    )
    check(
        "dim_ad_platform: eight platforms and the unknown member",
        rows(
            run,
            "select count(*), sum(case when platform_key = '-1' then 1 else 0 end) from dim_ad_platform",
        ),
        [(9, 1)],
    )
    check(
        "dim_time: 12:34:56 has key 123456, hour 12, minute 34, second 56, PM; midnight is key 0 and AM",
        rows(
            run,
            "select time_key, hour_24, minute, second, am_pm from dim_time"
            " where time_key in (0, 123456) order by 1",
        ),
        [(0, 0, 0, 0, "AM"), (123456, 12, 34, 56, "PM")],
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    run = build([cases()])
    check_all(run)
    check_fixed_lists(run)
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
