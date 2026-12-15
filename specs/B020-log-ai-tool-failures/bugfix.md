# Bugfix: Buddy tool failures are not logged

**Bugfix Branch**: `fix/B020-log-ai-tool-failures`
**Created**: 2026-12-12
**Status**: Fixed
**Affected project(s)**: ms-personal-routine-manager
**Input**: "why no ERROR logs while our AI agent reporting technical issue"

## 1. Report

**Expected behavior**: When a Buddy tool fails, the error and stack trace are in the app log.

**Actual behavior**: Buddy tells the user about a "technical issue"; prod `docker logs` has nothing.

**Environment**: prod (EC2), any Buddy chat that calls a tool.

**Severity**: Medium (prod failures can't be diagnosed)

## 2. Reproduction

**Smallest reproduction**: Make a tool's service call throw; call the tool; no log line.

**Reproduced?**: Yes, prod `docker logs app-app-1` (19 lines, no tool error) while Buddy reported a failure.

## 3. Investigation

| # | Hypothesis | How it was tested | Result |
|---|------------|-------------------|--------|
| H1 | Prod log level hides errors | `application-prod.yml`: root WARN, app package INFO; WARN/ERROR still shown | Ruled out |
| H2 | Whole chat call failed | `BuddyChatController` logs WARN on failure; none in prod log | Ruled out |
| H3 | Tool catch blocks swallow exceptions | `catch (Exception e) { return "Failed ...: " + e.getMessage(); }` with no log in DailyRoutineAiTools (4), DefaultRoutineAiTools (3), BuddyReadTools (2), ReflectionAiTools (4) | Confirmed |

## 4. Root Cause

**Location**: `service/aitools/{DailyRoutineAiTools,DefaultRoutineAiTools,BuddyReadTools,ReflectionAiTools}.java`

**Cause**: Tool exceptions are turned into text for the model and never logged.

**Blast radius**: Logging only. Tool return text to the model unchanged.

## 5. Regression Test

**Test kind**: Unit (log captured with `OutputCaptureExtension`)

## 6. Fix

`logger.warn("Buddy tool {} failed for user {}", ..., e)` in each `catch (Exception e)` of the tools. Expected user errors (`ResponseStatusException` in ReflectionAiTools) stay unlogged.

## 7. Verification

- [x] Regression test passes (failed before the fix)
- [x] Full suite: H2 466 passed, 7 skipped
