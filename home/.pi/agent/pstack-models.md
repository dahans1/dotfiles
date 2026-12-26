# pstack model configuration

pi models: opus=claude-bridge/claude-opus-5-6, fable=claude-bridge/claude-fable-5-2, sonnet=claude-bridge/claude-sonnet-5-6, haiku=claude-bridge/claude-haiku-5-5

feature, refactoring: sonnet
bug-fix: opus
perf-issue: opus
hillclimb: opus
judgment and prose: opus
strongest judgment: opus
arena runners: opus, sonnet, openai-codex/gpt-6.3-astra, openai-codex/gpt-6.2-sol
arena cross-judge pool: openai-codex/gpt-6.3-astra, openai-codex/gpt-6.2-sol, opus
swarm workers: sonnet
interrogate reviewers: opus, sonnet, openai-codex/gpt-6.3-astra, openai-codex/gpt-6.2-sol
thermos reviewers: opus
no-comments reviewer: opus

default effort: xhigh
session hook: on
