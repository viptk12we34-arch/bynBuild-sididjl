import contextlib
import io
import traceback

MAX_OUTPUT = 100_000

def run_code(source):
    output = io.StringIO()
    scope = {"__name__": "__main__"}
    try:
        with contextlib.redirect_stdout(output), contextlib.redirect_stderr(output):
            exec(compile(source, "<editor>", "exec"), scope, scope)
    except BaseException:
        traceback.print_exc(file=output)
    value = output.getvalue()
    if len(value) > MAX_OUTPUT:
        value = value[:MAX_OUTPUT] + "\\n\\n[تم اقتطاع المخرجات لتجاوز الحد]"
    return value
