"""비호의 hold(../biho/hold.py)를 그대로 쓰되, 밑바탕 뼈의 이름만 이 차의 것으로."""
import importlib.util
import os
import form

_s = importlib.util.spec_from_file_location('biho_hold', os.path.join(form.HERE, '..', 'biho', 'hold.py'))
_h = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_h)
globals().update({k: v for k, v in vars(_h).items() if not k.startswith('__')})


class Hold(_h.Hold):
    def add(self, p, mat='fit', bone='body', share=None, tag='', uv=None, skin=None, sym=None):
        return super().add(p, mat, bone, share, tag, uv, skin, sym)

    def both(self, p, mat='fit', bone='body', share=None, tag='', skin=None):
        return super().both(p, mat, bone, share, tag, skin)

    def many(self, p, places, mat='fit', bone='body', share=None, tag='', skin=None):
        super().many(p, places, mat, bone, share, tag, skin)


class On(_h.On):
    def __init__(self, b, f, bone='body', both=False, mat='fit'):
        super().__init__(b, f, bone, both, mat)
