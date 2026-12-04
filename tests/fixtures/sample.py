def add(a: int, b: int) -> int:
    return a + b


# deliberate type error, asserted by tests/integration/lsp_spec.lua
result: int = add(1, "2")
