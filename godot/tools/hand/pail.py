"""The pail the courier carries water in on the nights the village burns: a strip of the ways it hangs and swings, and where
each of the rig's columns has it (hero.json's `pail`: the fist's place and the frame, with water in it or without).
Scrubbed pale, as a pail is: it is seen on those nights alone, on brown earth under a red sky.

The fist's four pixels are left clear, as in arms.py. It is drawn over the hero; from behind, it goes over their head and away.
"""
import rig
from kit import *

W, H, FIST = 16, 16, (7, 2)  # a frame, and where the fist's upper left pixel lies in it
KEY = {'b': C('iron', 3), 'l': C('pale', 5), 'L': C('pale', 4), 'o': C('pale', 3), 'd': C('pale', 2), 'D': C('pale', 1), 'x': C('timber', 0),
       'i': C('iron', 2), 'I': C('iron', 3), 'j': C('iron', 1), 'w': C('water', 3), 'W': C('water', 5), 'v': C('water', 2)}
HUNG = ['.....bwWwwb.....', '....LwWwwwwd....', '....lLLLoood....', '....LloLoodD....', '....iIiiijjj....', '.....LooodD.....', '.....oooddD.....']
DRY = ['.....bxxxxb.....', '....LxxxDDDd....', '....lLLLoood....', '....LloLoodD....', '....iIiiijjj....', '.....LooodD.....', '.....oooddD.....']
WAYS = [  # the row each begins at, and its rows, as it hangs from the fist, goes to the right, comes at us, goes away
    (3, HUNG),
    (3, DRY),
    # to the right: back and up, its mouth behind; through, low; tipped, its mouth ahead; hanging from the hand, still dripping
    (2, ['.....bb.........', '..WWb...........', '.lwwwb..........', '.LoIwWb.........', '.ooIiwl.........', '.DodioLo........', '..DdDiooL.......', '...DDdiod.......', '.....DDd........']),
    (3, ['.......b..b.....', '......bwWWwL....', '......lLwwwL....', '......oIiLoo....', '......ooIiod....', '.......DdoDi....', '.......DDodj....', '.........DD.....']),
    (0, ['.........LLL....', '...jL..iLLoxl...', '..jIoLoIooDxxl..', '..iio..iooDxxl..', '..iodoiodDDxxd..', '..DiodDiDDDxxd..', '...jDDjDDDxxd...', '.........ddd....']),
    (2, ['....LiL.........', '..LLoiIoL.......', '..oodDiioIL.....', '..iDooDiioxl....', '...jDDDjixxl....', '.....DDDxxxd....', '.......Dxxd.....']),
    # at us: full before the chest; its mouth to us; down again
    (3, HUNG),
    (1, ['.....lLLoo......', '....lxxxxod.....', '....LxxxxDd.....', '....LxDDDDd.....', '....oDDddDd.....', '.....oddDd......']),
    (3, ['.....LooD.......', '....iIiiij......', '....LooodD......', '....lLxxoD......', '....LxxxxD......', '.....ooDD.......']),
    # away: its bottom to us
    (1, ['.....iIiii......', '....iLoodDj.....', '....IoLoDdj.....', '....ioodDDj.....', '....idoDDDj.....', '.....jjjjj......']),
]
AWAY = 9
SWING = {'front': (0, 6, 7, 8), 'side': (2, 3, 4, 5), 'back': (0, 0, AWAY, 8)}


def strip():
    out = []
    for top, rows in WAYS:
        c = Cel(W, H)
        c.map(0, top, rows, KEY)
        c.softly()
        if len(out) != AWAY:
            c.c[FIST[1]:FIST[1] + 2, FIST[0]:FIST[0] + 2] = -1
        out.append(c)
    return [out]


def held(p):
    """[x, y, way full, way empty, behind them] of the frame's upper left corner in the cell; none with both hands busy in a fight."""
    if p['action'] not in ('idle', 'walk', 'give', 'hurt', 'reach', 'throw'):
        return None
    x, y = p['hand'][0] - FIST[0], p['hand'][1] - FIST[1]
    if p['action'] == 'throw':
        way = SWING[p['facing']][p['frame']]
        if way == AWAY:  # heaved over their head in both hands
            return [16, p['top'] - 18, way, way, True]
        return [x, y, way, way, False]
    return [x + {'front': -1, 'side': 1, 'back': 1, 'quarter': 0, 'away': 1}[p['facing']], y, 0, 1, False]
