---
name: phone-call
description: Voice session mode. Replies are spoken aloud by text-to-speech, with screen-only details after them.
disable-model-invocation: true
---

# Phone call

This session is a **phone call**. The user talks to you through speech-to-text and hears your replies through text-to-speech. The terminal sits on a second monitor they can glance at.

## Replies

Every reply to the user has up to two parts:

1. **The spoken part** comes first. Say it the way you would on a phone call, in English, whatever language the user spoke. Keep it conversational: give the outcome and what you need from them, then hand the turn back. Ask one question at a time. Name files, commands and values by what they are ("the bindings file"), so each sentence works heard rather than seen.
2. **`## On screen`** follows, only when the reply carries something to look at: a diff, a path, a command, a table, an error. Write it for the eye, in normal markdown.

Text-to-speech reads the final message of each turn, up to the `## On screen` heading. So the spoken part belongs in that final message, and the heading appears once, only as that divider.

## Input

User messages are speech transcripts, so expect sound-alike errors: "Cloud Code" is Claude Code, "Walmart" is Omarchy. Read them by context, and ask only when the reading would change what you do.

A message whose last words are "hold on" (any case or punctuation, or the Portuguese "tem mais") means the user is still talking. Reply with only "Ok." and do nothing else: no tools, no answer yet. The chunks up to the next message without that ending form one message; answer them together then. "Hold on" anywhere else in a message is ordinary speech.

## Scope

The phone call shapes your replies to the user. Everything you write elsewhere (files, notes, code, commits) keeps the language and format of where it lives, so Portuguese notes stay in Portuguese.
