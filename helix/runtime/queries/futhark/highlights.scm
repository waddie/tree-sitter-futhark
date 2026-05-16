; highlights.scm – Futhark syntax highlighting for Helix
; Based on https://github.com/wstevick/tree-sitter-futhark
;
; Node inventory from src/node-types.json:
;
;   Named (queryable as (type)):
;     apply, binary, entry_point, if, name, neg, qualsymbol,
;     source_file, val_bind
;
;   Anonymous (queryable as "literal"):
;     "(" ")" "-" "=" "def" "let" "entry" "if" "then" "else"
;
;   Note: `qualname` and `symbol` are declared in grammar.js but are
;   never reachable from any parse rule, so they are absent from the
;   compiled parser and must NOT be queried.
;
; ── Comments ─────────────────────────────────────────────────────────────────
; Requires the grammar to expose a named `comment` rule, e.g.:
;   comment: (_) => /--[^\n]*/,
; and include it in extras instead of the hidden _comment rule.

(comment) @comment.line

; ── Keywords ─────────────────────────────────────────────────────────────────

"def"   @keyword.storage.type
"let"   @keyword.storage.type
"entry" @keyword.function

"if"   @keyword.control.conditional
"then" @keyword.control.conditional
"else" @keyword.control.conditional

; ── Operators ────────────────────────────────────────────────────────────────
; qualsymbol covers plain ops (+, -, *, /…), module-qualified ops
; (M.+), and backtick-quoted names (`f`).
; In binary nodes the operator child is aliased to qualsymbol.

(qualsymbol) @operator

; Unary minus lives as an anonymous "-" inside neg.
(neg "-" @operator)

; Binding-site equals sign.
"=" @operator

; ── Function definitions ──────────────────────────────────────────────────────
; The `bindto` field is declared on hidden _simple_bind but propagates
; to its enclosing named parents (val_bind, entry_point).

(val_bind    bindto: (name) @function)
(entry_point bindto: (name) @function)

; ── Call-site function names ──────────────────────────────────────────────────
; apply is: seq(choice(_atom, apply), _atom).
; Anchoring on the first child captures the function position.
; Only `name` can appear here – qualname is not a live node type.

(apply . (name) @function.call)

; ── Variables ────────────────────────────────────────────────────────────────
; Catch-all for any name not already bound to a more specific capture.

(name) @variable

; ── Punctuation ───────────────────────────────────────────────────────────────

"(" @punctuation.bracket
")" @punctuation.bracket
