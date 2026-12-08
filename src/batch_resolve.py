"""Resolve which subbatch(es) to scrape.

Agreed ops rules (America/New_York):

- Ops days 2026-11-05 through 2026-11-22 use three segments A/B/C
  (batch_phase 1/2/3). A opens at the ops-day switch. From 23:10 every
  scrape watches Slot for B; from 06:10 watches for C. A and C use the
  regular chute plan; B uses the secondary-split plan.
- Ops days 2026-11-23 through 2026-12-05: one Batch No per ops day. No A/B/C
  labels, no mid-ops Slot watches.
- From ops day 2026-12-06: A/B only (no C). A opens at 16:30, or earlier when
  the prior ops day's B ends. A→B has no fixed clock. B starts some time
  06:00–11:00; from 06:10 through the 10:50 scrape a Batch No change is B.
  After that window a Batch No change is the next ops day's A: once B is
  open, every scrape watches (no fixed end, including past 16:30); if B
  never appeared, that same next-A watch starts at 11:10. 16:10 stays on
  the saved batch. 16:30 is the fallback new-A open only if the batch has
  not changed yet.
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
# From ops day 2026-12-06 the B / next-A clocks are not fixed.
RESUME_BATCH2_WATCH_HOUR = 6
RESUME_BATCH2_WATCH_MINUTE = 10
RESUME_NEXT_A_WATCH_HOUR = 11
RESUME_NEXT_A_WATCH_MINUTE = 10

# Inclusive range that used A/B/C mid-ops Slot watches, then a gap, then A/B.
THREE_PHASE_FIRST_OPS_DAY = date(2026, 11, 5)
THREE_PHASE_LAST_OPS_DAY = date(2026, 11, 22)
TWO_PHASE_RESUME_OPS_DAY = date(2026, 12, 6)

EVENING_CONFIRMED_SOURCES = frozenset(
    {
        "slot_assignment",
        "slot_assignment_switch",
        "slot_assignment_refresh",
        "slot_assignment_batch2",
        "slot_assignment_batch3",
        "slot_assignment_next_a",
    }
)


def uses_three_phase(ops_day: date | None) -> bool:
    """True for ops days with mid-ops Slot watches (A/B/C historically, A/B from 12/6)."""
    if ops_day is None:
        return False
    if THREE_PHASE_FIRST_OPS_DAY <= ops_day <= THREE_PHASE_LAST_OPS_DAY:
        return True
    return ops_day >= TWO_PHASE_RESUME_OPS_DAY


def uses_resumed_two_phase(ops_day: date | None) -> bool:
    """True from ops day 2026-12-06: A/B only; B end opens the next ops day's A."""
    return ops_day is not None and ops_day >= TWO_PHASE_RESUME_OPS_DAY


def uses_resumed_three_phase(ops_day: date | None) -> bool:
    """Deprecated alias — from 12/6 the resumed mode is A/B only."""
    return uses_resumed_two_phase(ops_day)


def phase_for_ops_day(ops_day: date, phase_if_segmented: int = 1) -> int | None:
    """Store batch_phase only while segmented mid-ops mode is active."""
    if uses_three_phase(ops_day):
        return phase_if_segmented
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
    """While still on A, open Slot until Batch No changes to B.

    2026-11-05..11-22: from 23:10 ET through the rest of that ops day.
    From 2026-12-06: 06:10 through 10:50 ET only. B starts some time
    06:00–11:00. A change at 11:10 or later is the next ops day's A.
    """
    current = _as_eastern(now)
    if uses_resumed_two_phase(ops_day):
        if new_ops_window_started(current):
            return False
        if _at_or_after(current, RESUME_NEXT_A_WATCH_HOUR, RESUME_NEXT_A_WATCH_MINUTE):
            return False
        return _at_or_after(current, RESUME_BATCH2_WATCH_HOUR, RESUME_BATCH2_WATCH_MINUTE)
    if new_ops_window_started(current):
        return _at_or_after(current, BATCH2_WATCH_HOUR, BATCH2_WATCH_MINUTE)
    return True


def in_resumed_next_a_from_a_window(
    now: datetime | None = None, ops_day: date | None = None
) -> bool:
    """Still on A at 11:10 or later, before 16:30: the next Batch No is tomorrow's A."""
    current = _as_eastern(now)
    if not uses_resumed_two_phase(ops_day):
        return False
    if new_ops_window_started(current):
        return False
    return _at_or_after(current, RESUME_NEXT_A_WATCH_HOUR, RESUME_NEXT_A_WATCH_MINUTE)


def in_batch3_watch_window(now: datetime | None = None, ops_day: date | None = None) -> bool:
    """While on B, open Slot until Batch No changes.

    2026-11-05..11-22: from 06:10 ET — change is C (stops at the next 16:30).
    From 2026-12-06: as soon as B is open. That change is the next ops day's
    A. No fixed end time; keep watching past 16:30 until it changes.
    """
    current = _as_eastern(now)
    if uses_resumed_two_phase(ops_day):
        return True
    if new_ops_window_started(current):
        return False
    return _at_or_after(current, BATCH3_WATCH_HOUR, BATCH3_WATCH_MINUTE)


def batch2_watch_note(ops_day: date | None) -> str:
    if not uses_three_phase(ops_day):
        return ""
    if uses_resumed_two_phase(ops_day):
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

    # Mid-day B→next A already advanced past the current 16:30 window target.
    # Do not fall into evening awaiting until that next ops day's own watches.
    if (
        state
        and not state.awaiting_from
        and (state.source or "") == "slot_assignment_next_a"
        and state.job.operation_date > window_ops
    ):
        return False

    # Mid-ops B / post-B watches only during the segmented era.
    # Confirm against the saved ops day (not the 16:30 window target) so a
    # late B end on 12/6+ still watches after the next window has opened.
    if uses_three_phase(ops_for_watch):
        # Still on A: look for B (06:10–10:50) or, after 11:10, for next A's batch.
        if (
            state
            and window_batch1_confirmed(state, ops_for_watch)
            and phase == 1
            and (
                in_batch2_watch_window(current, ops_for_watch)
                or in_resumed_next_a_from_a_window(current, ops_for_watch)
            )
        ):
            return True

        # On B: C (11/05–11/22) or next A (12/6+, no fixed end time).
        if (
            state
            and window_batch1_confirmed(state, ops_for_watch)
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

    # Mid-ops watches.
    # 11/05–11/22: B from 23:10, C from 06:10 (same ops day).
    # From 12/06: a Batch No change 06:10–10:50 while on A is B. Once B is
    # open, or from 11:10 if still on A, a Batch No change opens the next
    # ops day's A (no C, no fixed end time).
    if (
        state
        and previous
        and not awaiting_from
        and window_batch1_confirmed(state, previous_ops or window_ops_now)
        and uses_three_phase(previous_ops)
        and phase in (1, 2)
    ):
        watching_batch2 = phase == 1 and in_batch2_watch_window(now, previous_ops)
        watching_next_a = phase == 1 and in_resumed_next_a_from_a_window(now, previous_ops)
        watching_after_b = phase == 2 and in_batch3_watch_window(now, previous_ops)
        if watching_batch2 or watching_next_a or watching_after_b:
            ops = previous_ops or window_ops_now
            if page_batch == previous:
                if watching_batch2:
                    label = "batch 2"
                elif uses_resumed_two_phase(ops):
                    label = "next ops-day A"
                else:
                    label = "batch 3"
                print(
                    f"Slot Assignment still shows {page_batch}; "
                    f"keep scraping phase {phase} while watching for {label} "
                    f"(operation date {ops})."
                )
                return ResolveResult(jobs=(job_with_phase(state.job, phase),))

            # From 12/6: B end → next ops day A (phase 1). Else classic C.
            if watching_batch2:
                new_ops = ops
                new_phase = 2
                source = "slot_assignment_batch2"
            elif uses_resumed_two_phase(ops):
                new_ops = ops + timedelta(days=1)
                new_phase = 1
                source = "slot_assignment_next_a"
            else:
                new_ops = ops
                new_phase = 3
                source = "slot_assignment_batch3"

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
                    operation_date=new_ops,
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
                f"(operation date {ops} → {new_ops}). "
                f"This run scrapes phase {phase} once more, then "
                f"{'next A' if source == 'slot_assignment_next_a' else f'phase {new_phase}'} "
                "first. No more Slot checks until the next watch window."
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
