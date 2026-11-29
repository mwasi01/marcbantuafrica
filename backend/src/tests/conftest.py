import sys
from types import ModuleType, SimpleNamespace


class _Response:
    @staticmethod
    def new(body=None, status=200, headers=None):
        return SimpleNamespace(body=body, status=status, headers=headers or {})


class _Object:
    @staticmethod
    def fromEntries(entries):
        return dict(entries)


_js = ModuleType("js")
_js.Response = _Response
_js.Object = _Object
sys.modules.setdefault("js", _js)
