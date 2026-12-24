"""Daily product activity, feature adoption and weekly retention against hand-written cases.

Part of testing plan T4. Written for the product team: how many identified people are active
each day on each platform, how much of that is anonymous traffic, how many use a feature
out of those active on their plan, and how many of each week's new users come back in the
weeks after. Run with the snowflake-codebase environment::

    python run_product_activity_figures_check.py
"""

from __future__ import annotations

from datetime import timedelta

from run_figures_check import TODAY, Rows, ago, build, result, rows
from run_scenarios import Run, check

SRC = "act"
THIS_WEEK = TODAY - timedelta(days=TODAY.weekday())


def week(back: int, offset: int = 0) -> str:
    """A day: the Monday of a week that many weeks before this one, plus an offset in days."""
    return (THIS_WEEK - timedelta(weeks=back) + timedelta(days=offset)).isoformat()


def event(
    key: str, who: str | None, when: str, kind: str, platform: str = "web"
) -> dict:
    """One product event."""
    return {
        "event_id": key,
        "source_system": SRC,
        "user_id": who,
        "event_type": kind,
        "event_timestamp": f"{when} 10:00:00",
        "platform": platform,
        "app_version": "1",
        "session_id": None,
    }


def session(
    key: str, who: str | None, when: str, size: tuple[int, int], *, ended: bool = True
) -> dict:
    """One session on the web; size is (duration seconds, event count)."""
    duration, count = size
    return {
        "session_id": key,
        "source_system": SRC,
        "user_id": who,
        "session_start": f"{when} 09:00:00",
        "session_end": f"{when} 09:30:00" if ended else None,
        "duration_seconds": duration,
        "event_count": count,
        "platform": "web",
    }


def user(who: str, tier: str, created: str) -> dict:
    """One product user."""
    return {
        "user_id": who,
        "source_system": SRC,
        "plan_tier": tier,
        "created_date": created,
    }


def activity() -> Rows:
    """A day of events from two tiers, nobody, and the web and phone; sessions on that day and the next."""
    first, second = ago(5), ago(4)
    return {
        "stg_dim_event_type": [
            {
                "event_type_id": "export",
                "source_system": SRC,
                "event_name": "export",
                "feature_category": "core",
                "display_name": "Export",
            }
        ],
        "stg_dim_product_user": [
            user("U1", "pro", ago(60)),
            user("U2", "free", ago(60)),
        ],
        "stg_fact_user_event": [
            event("E1", "U1", first, "export"),
            event("E2", "U1", first, "export"),
            event("E3", "U2", first, "export"),
            event("E4", "U2", first, "login"),
            *(event(f"A{n}", None, first, "login") for n in (1, 2, 3)),
            event("E5", "U1", first, "login", "ios"),
            event("E6", None, first, "export"),
        ],
        "stg_fact_user_session": [
            session("SS1", "U1", first, (100, 2)),
            session("SS2", "U2", first, (200, 4)),
            session("SS3", None, first, (60, 1)),
            session("SS4", "U1", first, (999, 9), ended=False),
            session("SS5", "U1", second, (50, 5)),
        ],
    }


def retention() -> Rows:
    """Users created in two weeks, active in some of the weeks after, and one who never was."""
    return {
        "stg_dim_product_user": [
            user("U1", "pro", week(4, 1)),
            user("U2", "free", week(4, 2)),
            user("U3", "free", week(4, 3)),
            user("U4", "pro", week(2, 1)),
            user("U5", "free", week(2, 2)),
        ],
        "stg_fact_user_event": [
            event("R1", "U1", week(4, 1), "login"),
            event("R2", "U1", week(3, 2), "login"),
            event("R3", "U1", week(1, 0), "login"),
            event("R4", "U2", week(4, 2), "login"),
            event("R5", "U2", week(3, 0), "login"),
            event("R6", "U3", week(3, 5), "login"),
            event("R7", "U4", week(2, 1), "login"),
            event("R8", "U4", week(1, 1), "login"),
        ],
    }


def check_activity(run: Run) -> None:
    """Daily activity and feature adoption."""
    first, second = ago(5), ago(4)
    check(
        "dt_user_activity_daily: identified people and anonymous events apart, sessions that ended, no false zeros",
        rows(
            run,
            "select activity_date, platform, dau, total_events, identified_events, anonymous_events,"
            " total_sessions, active_session_users, avg_session_duration_seconds, avg_events_per_session,"
            " events_per_dau from dt_user_activity_daily order by 1, 2",
        ),
        [
            (first, "ios", 1, 1, 1, 0, 0, 0, None, None, 1),
            (first, "web", 2, 8, 4, 4, 3, 2, 120, 2.33, 2),
            (second, "web", 0, 0, 0, 0, 1, 1, 50, 5, None),
        ],
    )
    check(
        "dt_feature_adoption: users of a feature over the people active on their tier, anonymous use kept as events",
        rows(
            run,
            "select usage_date, event_name, plan_tier, event_count, unique_users, total_dau,"
            " adoption_rate_pct from dt_feature_adoption order by 1, 2, 3",
        ),
        [
            (first, "export", "free", 1, 1, 1, 100),
            (first, "export", "pro", 2, 1, 1, 100),
            (first, "export", None, 1, 0, None, None),
        ],
    )


def check_retention(run: Run) -> None:
    """Weekly cohorts."""
    grid = [
        (week(4), "free", 2, [1, 2, 0, 0]),
        (week(4), "pro", 1, [1, 1, 0, 1]),
        (week(2), "free", 1, [0, 0]),
        (week(2), "pro", 1, [1, 1]),
    ]
    expected = [
        (cohort, tier, size, number, kept, round(kept / size * 100, 2))
        for cohort, tier, size, weeks in grid
        for number, kept in enumerate(weeks)
    ]
    check(
        "vw_user_retention_cohort: every complete week since sign-up has a row, none-active weeks as zero",
        rows(
            run,
            "select cohort_week, plan_tier, cohort_size, weeks_since_acquisition, active_users,"
            " retention_pct from vw_user_retention_cohort order by 1, 2, 4",
        ),
        expected,
    )


def main() -> int:
    """Build from the cases, create the reports and check them."""
    check_activity(build([activity()]))
    check_retention(build([retention()]))
    return result()


if __name__ == "__main__":
    raise SystemExit(main())
