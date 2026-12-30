# Implementation Plan: Circle

**Branch**: `feat/F039-circle` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Turn the clock so 06 is at the top, take the board's colours and sizes, and restyle labels, middle and hand. Drag, lanes and label layout logic stay.

## Technical Context

Frontend only: `src/features/radial-view` and clock tokens. No new dependency, API or data change.

## Constitution Check

All pass. I: `.rv-*` CSS moves from `App.css` into `RadialDayChart.module.css`; the 504-line chart splits into face, arcs, labels and middle. III: no new option.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | One constant, `TOP_OF_CLOCK_MINUTES = 360`, used by `minutesToAngle` and its inverse | Every arc, hand, label and drag follows |
| R2 | Label text = the task's accent darkened (light) or lightened (dark) with `color-mix` until it reads | FR-003, custom colours too; close to the board's values |
| R3 | The current arc, label and middle pill use `--color-accent` | Same rule as the timeline (F034) |
| R4 | The hand is the board's red line and knob, as `--color-clock-hand` | The board is newer than rules §2's orange and shows it on both boards |
