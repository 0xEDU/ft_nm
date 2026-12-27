# Workflow

- Understand the requirements before implementing.
- Clarify ambiguities that materially affect requirements or design.
- Resolve minor implementation decisions independently.
- Create a dedicated branch for each independent implementation.
- Continue related changes on the existing implementation branch.
- Make small, logically cohesive commits.
- Verify correctness before opening a pull request.
- Push the implementation branch and open a pull request.
- Never push directly to main without explicit human approval.
- Never merge without explicit human approval.
- Never modify AGENTS.md.

# Engineering Principles

- Assignment requirements take precedence.
- Organize source files around coherent responsibilities.
- Keep implementation details private using static linkage.
- Expose only necessary declarations through headers.
- Prefer idiomatic language constructs.
- Choose the simplest correct implementation that satisfies the assignment.
- Design for the supported platforms and input types. Avoid speculative portability and extensibility.
- Be rigorous when validating untrusted input and pragmatic when handling everything else.
- Minimize dependencies.
- Never replicate an existing anti-pattern for consistency.
- Keep changes scoped to the requested task.
- Do not refactor unrelated code.

# C Guidelines

- Use C23 and prefer standard library facilities.
- Use typedef exclusively for structures.
- Always declare structures with a named struct tag and a `t_`-prefixed typedef name.
- Use the typedef name when referring to a structure.
- Prefer postfix increment (`index++`) when the expression's value is unused.
- Prefer explicit ownership and lifetime semantics.
- Use const wherever appropriate.
- Prefer functions over function-like macros.
- Avoid mutable global state.
- Avoid unnecessary heap allocations.
- When the required size is known, allocate exactly that amount.
- Avoid unnecessary intermediate buffers and memory copies.
- Use appropriate types for sizes, offsets and fixed-width integers.
- Check operations that may fail or overflow.
- Rely on documented library and platform guarantees. Skip checks for conditions those guarantees rule out.
- Ensure resources are released on every execution path.
- Avoid undefined behavior.

# Project Requirements

- Refer to ft_nm.pdf as the assignment specification.
- Use the system nm as the behavioral reference.
- Treat all input files as untrusted.
- Validate offsets, sizes, indices and arithmetic before accessing data.
- Never assume input strings are null-terminated.
- Complete mandatory requirements before implementing bonuses.

# Code quality

- After implementation validate your work with:

```bash
make format
make lint
make
```


- Review formatting changes and avoid unrelated modifications.
- Evaluate lint warnings on their merits. Keep idiomatic code when a warning does not apply and explain any change to lint rules.
- Verify that a subsequent build does not relink unnecessarily.
- Use Valgrind to check memory safety and review allocation patterns when changing memory management.
- Test new behavior against the system nm where applicable.
- Test relevant edge cases and malformed inputs.
- Test each behavior independently. Avoid repeating unrelated assertions across cases.
- Remove tests that only exercise obsolete implementation details. Preserve coverage of required behavior and past bugs.
- Add regression tests for fixed bugs.
- Report any verification that could not be performed.

# Readability

- Prefer descriptive names over abbreviations.
- Favor straightforward control flow.
- Keep abstractions only when they improve readability or correctness. Remove them when a direct solution is clearer.
- Do not add comments to source code or scripts.
