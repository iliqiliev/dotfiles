; extends

; Highlight strings that start with a `--sql` comment as SQL:
;   connection.execute(
;       """--sql
;       SELECT 1;
;       """)

((string_content) @injection.content
  (#lua-match? @injection.content "^%s*%-%-%s*sql%f[%W]")
  (#set! injection.language "sql"))
