"""Resolve which subbatch(es) to scrape.

Agreed ops rules (America/New_York):

- Ops days 2026-11-05 through 2026-11-22 use three segments A/B/C
  (batch_phase 1/2/3). A opens at the ops-day switch. From 23:10 every
  scrape watches Slot for B; from 06:10 watches for C. A and C use the
  regular chute plan; B uses the secondary-split plan.
- Ops days 2026-11-23 through 2026-12-05: one Batch No per ops day. No A/B/C
  labels, no mid-ops Slot watches.
- From ops day 2026-12-06: A/B/C again. A still opens at 16:30. From 06:10
  every scrape watches Slot for B (B may start any time 06:00–11:00). From
  11:10 every scrape watches Slot for C (C may start any time after 11:00).
  If B has not appeared by 11:10, the first Batch No change is still B, and
  the following scrapes keep watching for C. Once C is seen, Slot checks
  stop until the next 16:30. Still 16:10 last scrape / 16:30 new-batch open.
- Closing slot (16:00-16:29 from 2026-11-08 / ops day 11/9; was 19:00-19:29):
  never open Slot Assignment; use the saved batch. On an early-switch date
  that closing slot is one hour earlier.
- From the ops-day open (16:30 from 2026-11-08) until Slot Batch No leaves
  the pre-switch value, every run opens Slot Assignment (early-switch
  evenings start at 18:30 / 17:30).
- If a Slot check fails, the next run must try again (do not mark confirmed).
- --refresh-batch adopts the live page Batch No outside the wait loop.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date, datetime, timedelta
from typing import TYPE_CHECKING

from .batch_state import BatchState, load_batch_state, save_batch_state
from .config import (
    Settings,
    SubbatchJob,
    _as_eastern,
    current_subbatch_job,
    is_closing_scrape_slot,
    job_with_phase,
    new_ops_window_started,
    operation_date_from_subbatch,
)
from .sheets import fetch_subbatch_for_date
from .slot_assignment import fetch_batch_from_slot_assignment

if TYPE_CHECKING:
    from .session import UniUniSession

BATCH2_WATCH_HOUR = 23
BATCH2_WATCH_MINUTE = 10
BATCH3_WATCH_HOUR = 6
BATCH3_WATCH_MINUTE = 10
# From ops day 2026-12-06 the B/C clocks are not fixed.
RESUME_BATCH2_WATCH_HOUR = 6
RESUME_BATCH2_WATCH_MINUTE = 10
RESUME_BATCH3_WATCH_HOUR = 11
RESUME_BATCH3_WATCH_MINUTE = 10

# Inclusive range that used A/B/C mid-ops Slot watches, then a gap, then resume.
THREE_PHASE_FIRST_OPS_DAY = date(2026, 11, 5)
THREE_PHASE_LAST_OPS_DAY = date(2026, 11, 22)
THREE_PHASE_RESUME_OPS_DAY = date(2026, 12, 6)

EVENING_CONFIRMED_SOURCES = frozenset(
    {
        "slot_assignment",
        "slot_assignment_switch",
        "slot_assignment_refresh",
        "slot_assignment_batch2",
        "slot_assignment_batch3",
    }
)


def uses_three_phase(ops_day: date | None) -> bool:
    """True for ops days that have A/B/C segments and mid-ops Slot watches."""
    if ops_day is None:
        return False
    if THREE_PHASE_FIRST_OPS_DAY <= ops_day <= THREE_PHASE_LAST_OPS_DAY:
        return True
    return ops_day >= THREE_PHASE_RESUME_OPS_DAY


def uses_resumed_three_phase(ops_day: date | None) -> bool:
    """True from ops day 2026-12-06, when B/C start times are not on a fixed clock."""
    return ops_day is not None and ops_day >= THREE_PHASE_RESUME_OPS_DAY


def phase_for_ops_day(ops_day: date, phase_if_three: int = 1) -> int | None:
    """Store batch_phase only while three-segment mode is active."""
    if uses_three_phase(ops_day):
        return phase_if_three
    return None


@dataclass(frozen=True)
class ResolveResult:
    """One scrape run may cover two batches when a mid-ops switch is first seen."""

    jobs: tuple[SubbatchJob, ...]
    # After scraping jobs[0] (closing batch) and before jobs[1], record the
    # regular-plan cutover clock (11/5 C: 458-config → 第一次分拣模版1103).
    regular_plan_switch: bool = False

    @property
    def job(self) -> SubbatchJob:
        return self.jobs[-1]


def switch_window_operation_date(now: datetime | None = None) -> date:
    """Ops date for the active post-open switch window.

    From 2026-11-08: Nov 8 16:30 -> Nov 9; Nov 9 01:10 -> Nov 9.
    Earlier evenings used 19:30 the same way.
    """
    current = _as_eastern(now)
    if new_ops_window_started(current):
        window_start = current.date()
    else:
        window_start = current.date() - timedelta(days=1)
    return window_start + timedelta(days=1)


def window_batch1_confirmed(state: BatchState | None, window_ops: date) -> bool:
    """True after the evening Slot Batch No has switched for this ops-day window."""
    if state is None or state.awaiting_from:
        return False
    if state.job.operation_date != window_ops:
        return False
    return (state.source or "") in EVENING_CONFIRMED_SOURCES


def _at_or_after(current: datetime, hour: int, minute: int) -> bool:
    return current.hour > hour or (current.hour == hour and current.minute >= minute)


def in_batch2_watch_window(now: datetime | None = None, ops_day: date | None = None) -> bool:
    """While still on A, open Slot until Batch No changes.

    2026-11-05..11-22: from 23:10 ET through the rest of that ops day.
    From 2026-12-06: from 06:10 ET until the ops-day close. B may start any
    time from 06:00 through 11:00, so a still-A afternoon keeps watching.
    """
    current = _as_eastern(now)
    if uses_resumed_three_phase(ops_day):
        if new_ops_window_started(current):
            return False
        return _at_or_after(current, RESUME_BATCH2_WATCH_HOUR, RESUME_BATCH2_WATCH_MINUTE)
    if new_ops_window_started(current):
        return _at_or_after(current, BATCH2_WATCH_HOUR, BATCH2_WATCH_MINUTE)
    return True


def in_batch3_watch_window(now: datetime | None = None, ops_day: date | None = None) -> bool:
    """While on B, open Slot until Batch No changes to C.

    2026-11-05..11-22: from 06:10 ET.
    From 2026-12-06: from 11:10 ET. If B itself is first seen after 11:10,
    the next scrape is already inside this window.
    """
    current = _as_eastern(now)
    if new_ops_window_started(current):
        return False
    if uses_resumed_three_phase(ops_day):
        return _at_or_after(current, RESUME_BATCH3_WATCH_HOUR, RESUME_BATCH3_WATCH_MINUTE)
    return _at_or_after(current, BATCH3_WATCH_HOUR, BATCH3_WATCH_MINUTE)


def batch2_watch_note(ops_day: date | None) -> str:
    if not uses_three_phase(ops_day):
        return ""
    if uses_resumed_three_phase(ops_day):
        return " Next Slot watch for batch 2 starts at 06:10 ET."
    return " Next Slot watch for batch 2 starts at 23:10 ET."


def should_poll_slot_assignment(
    now: datetime | None = None,
    *,
    state: BatchState | None,
) -> bool:
    """Whether this run must open Slot Assignment."""
    current = _as_eastern(now)
    window_ops = switch_window_operation_date(now)

    # Closing :10 uses saved batch only.
    if is_closing_scrape_slot(current):
        return False

    # Ops-day open: still waiting for Batch No to leave the pre-switch value.
    if state and state.awaiting_from:
        return True

    phase = state.phase if state else 1
    ops_for_watch = state.job.operation_date if state else window_ops

    # Mid-ops B/C watches only during the three-segment era.
    if uses_three_phase(ops_for_watch):
        # Still on batch 1 inside the B watch: look for batch 2.
        if (
            state
            and window_batch1_confirmed(state, window_ops)
            and phase == 1
            and in_batch2_watch_window(current, ops_for_watch)
        ):
            return True

        # On batch 2 inside the C watch: look for batch 3.
        if (
            state
            and window_batch1_confirmed(state, window_ops)
            and phase == 2
            and in_batch3_watch_window(current, ops_for_watch)
        ):
            return True

    # Already confirmed for this window and not in a watch window.
    if window_batch1_confirmed(state, window_ops):
        return False

    # Ops-day open: every run from the switch until the first switch is confirmed.
    if new_ops_window_started(current):
        return True

    # Catch-up: the open was missed/skipped and this window is not confirmed.
    return True


def resolve_job(
    settings: Settings,
    *,
    subbatch_override: str | None = None,
    machine_id_override: int | None = None,
    use_sheet: bool = False,
    refresh_batch: bool = False,
    headless: bool = True,
    now: datetime | None = None,
    session: "UniUniSession | None" = None,
) -> ResolveResult:
    machine_id = (
        machine_id_override
        if machine_id_override is not None
        else settings.machine_id_override or 9
    )

    subbatch = subbatch_override or settings.subbatch_override
    if subbatch:
        return ResolveResult(
            jobs=(
                SubbatchJob(
                    operation_date=operation_date_from_subbatch(subbatch),
                    subbatch=subbatch,
                    machine_id=machine_id,
                ),
            )
        )

    if use_sheet:
        clock_job = current_subbatch_job(now=now, machine_id=machine_id)
        return ResolveResult(
            jobs=(fetch_subbatch_for_date(settings, clock_job.operation_date),)
        )

    state = load_batch_state(machine_id=machine_id)
    should_refresh = refresh_batch or should_poll_slot_assignment(now, state=state)

    if should_refresh:
        return _resolve_from_slot_assignment(
            settings,
            machine_id=machine_id,
            state=state,
            headless=headless,
            now=now,
            session=session,
            adopt_page_batch=refresh_batch
            and not should_poll_slot_assignment(now, state=None),
        )

    if state:
        saved_phase = phase_for_ops_day(state.job.operation_date, state.phase)
        print(
            f"Using saved batch: {state.job.subbatch} "
            f"(operation date {state.job.operation_date}"
            f"{f', phase {saved_phase}' if saved_phase is not None else ''})"
        )
        return ResolveResult(jobs=(job_with_phase(state.job, saved_phase),))

    fallback_clock = current_subbatch_job(now=now, machine_id=machine_id)
    fallback = job_with_phase(
        fallback_clock,
        phase_for_ops_day(fallback_clock.operation_date, 1),
    )
    save_batch_state(fallback, source="clock_bootstrap", phase=1)
    print(
        f"No saved batch yet; bootstrapped from clock: {fallback.subbatch} "
        f"(operation date {fallback.operation_date}). "
        "Will poll Slot Assignment from next ops-day open until Batch No changes."
    )
    return ResolveResult(jobs=(fallback,))


def _resolve_from_slot_assignment(
    settings: Settings,
    *,
    machine_id: int,
    state: BatchState | None,
    headless: bool,
    now: datetime | None,
    adopt_page_batch: bool = False,
    session: "UniUniSession | None" = None,
) -> ResolveResult:
    previous = state.job.subbatch if state else None
    previous_ops = state.job.operation_date if state else None
    awaiting_from = state.awaiting_from if state else None
    phase = state.phase if state else 1
    window_ops = (
        state.window_operation_date
        if state and state.window_operation_date
        else switch_window_operation_date(now)
    )

    if session is not None:
        page_job = session.fetch_batch(machine_id=machine_id)
    else:
        page_job = fetch_batch_from_slot_assignment(
            settings,
            machine_id=machine_id,
            headless=headless,
        )
    page_batch = page_job.subbatch
    window_ops_now = switch_window_operation_date(now)

    # Forced mid-day refresh: page Batch No is the batch in use right now.
    if adopt_page_batch:
        ops = (
            previous_ops
            if previous_ops == window_ops_now
            else operation_date_from_subbatch(page_batch)
        )
        keep_phase = phase_for_ops_day(
            ops,
            phase if previous_ops == window_ops_now else 1,
        )
        state_phase = keep_phase if keep_phase is not None else 1
        job = job_with_phase(
            SubbatchJob(
                operation_date=ops,
                subbatch=page_batch,
                machine_id=machine_id,
            ),
            keep_phase,
        )
        save_batch_state(
            job,
            source="slot_assignment_refresh",
            awaiting_from=None,
            window_operation_date=None,
            phase=state_phase,
        )
        print(
            f"Refreshed current batch from Slot Assignment: {job.subbatch} "
            f"(operation date {job.operation_date}"
            f"{f', phase {keep_phase}' if keep_phase is not None else ''})"
        )
        return ResolveResult(jobs=(job,))

    # Mid-ops watches. 11/05–11/22: B from 23:10, C from 06:10.
    # From 12/06: B from 06:10, C from 11:10. A change while still on A is B
    # even after 11:10; C is only the change after B is already open.
    if (
        state
        and previous
        and not awaiting_from
        and window_batch1_confirmed(state, window_ops_now)
        and uses_three_phase(previous_ops)
        and phase in (1, 2)
    ):
        watching_batch2 = phase == 1 and in_batch2_watch_window(now, previous_ops)
        watching_batch3 = phase == 2 and in_batch3_watch_window(now, previous_ops)
        if watching_batch2 or watching_batch3:
            ops = previous_ops or window_ops_now
            if page_batch == previous:
                label = "batch 2" if watching_batch2 else "batch 3"
                print(
                    f"Slot Assignment still shows {page_batch}; "
                    f"keep scraping phase {phase} while watching for {label} "
                    f"(operation date {ops})."
                )
                return ResolveResult(jobs=(job_with_phase(state.job, phase),))

            new_phase = 2 if watching_batch2 else 3
            source = (
                "slot_assignment_batch2"
                if watching_batch2
                else "slot_assignment_batch3"
            )
            old_job = job_with_phase(
                SubbatchJob(
                    operation_date=ops,
                    subbatch=previous,
                    machine_id=machine_id,
                ),
                phase,
            )
            new_job = job_with_phase(
                SubbatchJob(
                    operation_date=ops,
                    subbatch=page_batch,
                    machine_id=machine_id,
                ),
                new_phase,
            )
            save_batch_state(
                new_job,
                source=source,
                awaiting_from=None,
                window_operation_date=None,
                phase=new_phase,
            )
            plan_switch = (
                new_phase == 3
                and THREE_PHASE_FIRST_OPS_DAY <= ops <= THREE_PHASE_LAST_OPS_DAY
            )
            print(
                f"Phase {phase} → {new_phase} batch switch: {previous} -> {page_batch} "
                f"(operation date {ops}). "
                f"This run scrapes phase {phase} once more, then phase {new_phase} first. "
                "No more Slot checks until the next watch window."
            )
            if plan_switch:
                print(
                    "Will record regular-plan cutover clock after the closing-batch "
                    "scrape (458-config end / 第一次分拣模版1103 start)."
                )
            return ResolveResult(
                jobs=(old_job, new_job),
                regular_plan_switch=plan_switch,
            )

    # First poll of the evening window: remember the pre-switch Batch No.
    if previous and not awaiting_from:
        awaiting_from = previous
        window_ops = window_ops_now
        print(
            f"Slot poll start for ops {window_ops}: "
            f"waiting for Batch No to change from {awaiting_from}."
        )

    # Evening open switched: page value is the new ops day's batch.
    if awaiting_from and page_batch != awaiting_from:
        new_phase = phase_for_ops_day(window_ops_now, 1)
        job = job_with_phase(
            SubbatchJob(
                operation_date=window_ops_now,
                subbatch=page_batch,
                machine_id=machine_id,
            ),
            new_phase,
        )
        save_batch_state(
            job,
            source="slot_assignment_switch",
            awaiting_from=None,
            window_operation_date=None,
            phase=1,
        )
        print(
            f"Batch switched: {awaiting_from} -> {page_batch} "
            f"(operation date {job.operation_date}"
            f"{f', phase {new_phase}' if new_phase is not None else ''})."
            f"{batch2_watch_note(window_ops_now)}"
        )
        return ResolveResult(jobs=(job,))

    # Still old on the page: scrape old batch; check again next run.
    if awaiting_from and page_batch == awaiting_from:
        closing_ops = previous_ops or page_job.operation_date
        # Keep the prior ops-day phase on the closing batch (do not force #1).
        if uses_three_phase(closing_ops):
            keep_phase = phase if phase in (1, 2, 3) else 3
        else:
            keep_phase = None
        state_phase = keep_phase if keep_phase is not None else 1
        job = job_with_phase(
            SubbatchJob(
                operation_date=closing_ops,
                subbatch=page_batch,
                machine_id=machine_id,
            ),
            keep_phase,
        )
        save_batch_state(
            job,
            source="slot_assignment_waiting",
            awaiting_from=awaiting_from,
            window_operation_date=window_ops,
            phase=state_phase,
        )
        print(
            f"Slot Assignment still shows {page_batch}; "
            f"keep using old batch (target ops {window_ops}). "
            "Will check again next run."
        )
        return ResolveResult(jobs=(job,))

    # No prior saved batch: adopt page value for this window.
    new_phase = phase_for_ops_day(window_ops_now, 1)
    job = job_with_phase(
        SubbatchJob(
            operation_date=window_ops_now,
            subbatch=page_batch,
            machine_id=machine_id,
        ),
        new_phase,
    )
    save_batch_state(job, source="slot_assignment", phase=1)
    print(
        f"Loaded batch from Slot Assignment: {job.subbatch} "
        f"(operation date {job.operation_date}"
        f"{f', phase {new_phase}' if new_phase is not None else ''})."
        f"{batch2_watch_note(window_ops_now)}"
    )
    return ResolveResult(jobs=(job,))
