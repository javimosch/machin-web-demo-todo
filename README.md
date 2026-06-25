# machin-web-demo-todo — a reactive todo app with **text input**, in machin

The canonical todo app, with **state, logic, and rendering entirely in machin**,
compiled to WebAssembly. The new piece: a real `<input>` — the typed text flows
**into** the wasm module (machin v0.57's `ptr_str`), where it's stored and rendered
reactively. No `innerHTML` churn: adding inserts one row, toggling re-renders one
row, deleting removes one.

![screenshot](screenshot.png)

## The string-input bridge

Strings already flowed *out* of wasm (machin returns a memory pointer the host
decodes). Text input is the *into-wasm* direction:

```go
// app.src
export func add_buf(n) (p) { p = alloc(n + 1) }   // host writes n bytes + a NUL here
export func add(p) { let t = ptr_str(p)  free(p)  /* …store t… */ }
```

```js
// the host writes the input's UTF-8 into the buffer, then calls add(ptr)
const bytes = new TextEncoder().encode(input.value);
const p = Number(instance.exports.add_buf(BigInt(bytes.length)));
new Uint8Array(memory.buffer).set(bytes, p);
instance.exports.add(BigInt(p));
```

`ptr_str(ptr)` reads the NUL-terminated UTF-8 into an MFL string — multibyte and
emoji included.

## The reactive model ([`reactive.src`](reactive.src), from machin/framework)

- **signals** hold the todo arrays (text / done); `set` notifies dependents.
- **`computed`** derives the live "active" count.
- **`each`** does keyed list reconciliation. Each todo is keyed by `id*100 + done`,
  so toggling changes the key and re-renders **only that row**; adding/deleting
  emit a single insert/remove.
- **`mount` / `slot` / `list`** — the component declares its markup (a static input,
  the list, a bound footer) and reactivity in one place.

The JS host is ~30 generic lines (instantiate, the DOM ops, write-string-in, click
delegation). All app logic is MFL.

## Build & run

Needs `machin` (**v0.57.0+** for `ptr_str`) and [`zig`](https://ziglang.org).

```sh
./build.sh                       # → app.wasm
python3 -m http.server 8000      # serve over http (not file://)
# open http://localhost:8000/  ·  type a todo, Enter or “add”; click to toggle; × to delete
```

## What's next

This rounds out the reactive toolkit (signals, computed, keyed lists, templating,
**and forms**). For a full app — server + API + persistence — see the isomorphic
[boilerplate](https://github.com/javimosch/boilerplate-cli-ui-machin-isomorphic) and
the [web north star](https://github.com/javimosch/machin/blob/main/docs/NORTH-STAR-WEB.md).

## License

MIT
