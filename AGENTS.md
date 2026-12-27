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
- Prefer simplicity over speculative extensibility.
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
- Use appropriate types for sizes, offsets and fixed-width integers.
- Check operations that may fail or overflow.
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
- Verify that a subsequent build does not relink unnecessarily.
- Test new behavior against the system nm where applicable.
- Test relevant edge cases and malformed inputs.
- Add regression tests for fixed bugs.
- Report any verification that could not be performed.

# Readability

- Prefer descriptive names over abbreviations.
- Favor straightforward control flow.
- Do not add comments to source code or scripts.
