from pkg.a import greet

print(greet("x"))

# deliberate type error, only reported in workspace mode
bad: int = "nope"
