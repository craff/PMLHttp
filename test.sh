#!/bin/sh
# All the tests. To run from the root of the repository, with [lib] of PML in the current directory.
pml=${PML:-pml}
dir=$(mktemp -d)
code=0
fail() { echo "FAILED: $1"; cat "$dir/log"; code=1; }

# these programs print only "ok"
for f in tests/*.pml; do
  $pml --quiet -c "$f" -o "$dir/exe" > "$dir/log" 2>&1 && "$dir/exe" > "$dir/log" 2>&1 \
    && PML_GC=size=1,min=1,max=2 "$dir/exe" >> "$dir/log" 2>&1 \
    && grep -q '^ok$' "$dir/log" && ! grep -vq '^ok$' "$dir/log" || fail "$f"
done

# the program and the interpreter give the same answers
for f in tests/compute/*.pml; do
  $pml --quiet "$f" > "$dir/log" 2>&1 && $pml --quiet --recompile "$f" 2> /dev/null | grep -v '^\[.*\.pml\]' > "$dir/ref" \
    && $pml --quiet -c "$f" -o "$dir/exe" > "$dir/log" 2>&1 && "$dir/exe" > "$dir/out" && cmp "$dir/ref" "$dir/out" > "$dir/log" \
    && test -s "$dir/ref" || fail "$f"
done

# these servers never end: they are only compiled
for f in bench/*.pml; do $pml --quiet -c "$f" -o "$dir/exe" > "$dir/log" 2>&1 || fail "$f"; done

# a wrong program is refused: a name may not start with a point
sed "s/if d =?₈ '.' { false } else/if d =?₈ '.' { true } else/" http/safe_path.pml > http/wrong_safe_path.pml
if cmp -s http/safe_path.pml http/wrong_safe_path.pml || $pml --quiet http/wrong_safe_path.pml > "$dir/log" 2>&1 || ! grep -q "ERR" "$dir/log"
then fail "wrong version of http/safe_path.pml"; fi
rm -f http/wrong_safe_path.*

rm -r "$dir"
exit $code
