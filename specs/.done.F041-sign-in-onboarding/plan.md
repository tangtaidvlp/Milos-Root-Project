# Implementation Plan: Sign-in and onboarding

**Branch**: `feat/F041-sign-in-onboarding` | **Date**: 2026-12-31 | **Spec**: [spec.md](spec.md)

## Summary

Restyle `AuthPage`, `OnboardingPage` and the walkthrough with the shared parts; their CSS moves from `App.css` to modules.

## Technical Context

Frontend only. No new dependency, API or data change.

## Constitution Check

All pass. IV: sign-in logic, autofill and error handling aren't touched.

## Decisions

| # | Decision | Why |
|---|---|---|
| R1 | The hero illustration goes; the logo and Buddy's face take its place | Rules §1: no decoration without a job; it used its own colour set |
| R2 | One form panel with a switch at the top, instead of two sliding panels | Rules §5: one kind of switch; simpler on phones |
| R3 | The onboarding page keeps its own frame (no sidebar), as three panels like the shell | The app isn't open yet, but it should feel the same |
