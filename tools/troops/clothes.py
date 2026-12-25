"""두 병사의 옷: 재단(cut)하고 자세에 맞춰 주름을 잡음(wear). python clothes.py cut|wear <사람 ...>  (방법은 tools/singung/uniform.py의 것 그대로)"""
import sys
import look
import uniform

if __name__ == '__main__':
    for who in sys.argv[2:] or look.WHO:
        uniform.cut(who) if sys.argv[1] == 'cut' else uniform.wear(who, who + '_ready')
