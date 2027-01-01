# Changelog

## 2.1.0

- Add `initialize_checked()` to return GLFW's initialization error and its
  description to V callers.
- Recover from a missed X11 window mapping notification during startup.
- Support Windows native build paths containing spaces.
- Generate and check the bindings with V tooling, and document the owned-data
  helpers and runnable examples.
