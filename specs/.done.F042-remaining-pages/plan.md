# Implementation Plan: Remaining pages

**Branch**: `feat/F042-remaining-pages` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Apply the shared parts to the last pages, move their CSS from `App.css` to modules, then delete what is left over.

## Technical Context

Frontend only. No new dependency, API or data change.

## Constitution Check

All pass.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | One e2e `accessibility.spec.ts` loops over pages, sizes and themes with the axe package already installed | FR-004 |
