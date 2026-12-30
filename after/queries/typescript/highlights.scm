;; extends
"export" @keyword.export
"import" @keyword.import

[
 (undefined)
 (null)
 (false)
] @constant.falsy

(import_clause 
  [
    (identifier) @import.identifier
    (named_imports (import_specifier 
      [
        name: (identifier) @import.identifier
        alias: (identifier) @import.identifier
      ]
    ))
    (namespace_import (identifier) @import.identifier)
  ]
)

; The ECMA query also marks capitalized identifiers as types. Let Yugen
; remove the inherited type style from declarations and constants only.
((variable_declarator
  name: (identifier) @yugen.variable)
  (#lua-match? @yugen.variable "^[A-Z]")
  (#set! priority 105))

((identifier) @yugen.constant
  (#lua-match? @yugen.constant "^_*[A-Z][A-Z%d_]*$")
  (#set! priority 106))
