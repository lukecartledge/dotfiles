# Coding Style

## Immutability

Prefer returning new objects to mutating existing ones, because hidden side effects are hard to debug. Where the codebase or framework mutates by convention, such as ActiveRecord, follow it.

## File Organization

- Keep files focused: 200-400 lines is typical, 800 the most
- Extract utilities from large modules
- Organize by feature/domain, not by type

## Error Handling

- Handle errors that can happen, and never silently swallow one.
- Give users a clear message, and log the detail on the server.

## Input Validation

Validate at system boundaries:
- Validate all user input before processing
- Use schema-based validation where available
- Fail fast with clear error messages
- Never trust external data (API responses, user input, file content)
