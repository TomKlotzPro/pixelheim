"""The three squads the crown signs for once there is a yard to drill them in (town.json's `guard`): the arms of Ned, of Bess and of Jem
(folk_guard.py), nine heads of their own."""
from folk_guard import GUARD, HAT, R

# Under the kettle hat, its front, its side and its back.
BEARD = (HAT + R('.HsSSSSSsj. .Hfffffffj. .Hf^fff^fj. .hfefffefj. .HpfsFsfpj. .HhhsffhhJ. ..HhhhhhJ.. ...hhhhJ...'),
         HAT + R('.HhhhhjsSSS. .Hhhhhhjfff. .Hhhhjsff^f. .hhhfFssfeff ..jhh.ssfffp ...hhhhhsff. ....hhhhhhj. .....hhhhj..'),
         HAT + R('.HHhhhhhhj. .HhhjhhjhJ. .Fhjhhjhjf. .shjhhjhjs. ..jjhhjjj.. ...sssss...'))
BOB = (HAT + R('.HHhhhhhjj. HHhfffffhhj Hhf^fff^fhj Hhfefffefhj Hhpfffffphj hhj.sff.hhj .hj.....hj.'),
       HAT + R('.HHhhhhjsSS. HHhhhhhjfff. HHhhhhjff^f. HhhhhFssfeff Hhhhjj.ssffp hhhhj...ssf. .hhj........'),
       HAT + R('.HHhhhhhjj. HHhhhjhhhjj HhhhhjhhhjJ HhhhjjhhhjJ hhhhjhhhjjJ hhhjjhhhjjJ .hhjjjjjjJ.'))
LAD = (HAT + R('.HhSHSHShj. .hfffffffj. .sf^fff^fs. .sfefffefs. ..pfffffp.. ...sfffs...'),
       HAT + R('.HhhhjhHShS. .Hhhhjjffff. .hhhjsff^ff. .hhhfFssfeff ..jj.ssfffp. .......ssf..'),
       HAT + R('.HhHhhHhhj. .HhhjhhjhJ. .Fhjhhjhjf. .shjhhjhjs. ..jjhhjjj.. ...sssss...'))
# A cap of iron with a bar down the nose: whoever wears it has stopped complaining.
NASAL = R('....444.... ..5544433.. .554444332. .544443322. 55333332221')
BRAID = (NASAL + R('.HsSS4SSsj. .Hfff4fffj. .hf^f3f^fj. .hfef3fefj. .hpfffffpj. .Hh.sff.hj. .Hh.....hj. .hH.....Hj. .hh.....hj. .rr.....rr.'),
         NASAL + R('.HhhhhjsSS4. .Hhhhhhjff4. .Hhhhjsff^3. .hhhfFssfe3f .hhjj.ssfffp .hHj....ssf. .Hhj........ .hHj........ .hhj........ .rr.........'),
         NASAL + R('.HHhhhhhhj. .HhhhjjhhJ. .HhhjHhjhJ. .hhjhHhjjJ. ..hjHhhjJ.. ....hHhj... ....Hhhj... ....hHhj... .....hj.... .....rr....'))
BULL = (NASAL + R('.ssSS4SSsS. .sfff4fffs. .Ff^f3f^fF. .sfef3fefs. .HhhhFhhhj. .hhjpfphjj. ..hhhhhhj.. ...hhhhj...'),
        NASAL + R('.ssssssSSS4. .ssssssfff4. .ssssFsff^3. .SssfFssfe3f ..sss.HhhhFp ...sshhhjpf. ....shhhhhj. ......hhhj..'),
        NASAL + R('.SssssssSS. .sssssssss. .FsssssssF. .SsssssssS. ..SsSssSS.. ...SsSsS...'))
CURLS = (NASAL + R('H.hSS4SSh.j HhSff4ffshj HhF^f3f^Fhj hHhef3fehHj HhpfffffphJ hHh.sff.hHj .hJh...hJh.'),
         NASAL + R('H.hHhjhsSS4. HhHhhHhjff4. hHhhHhjff^3. HhHhFhsfe3f. hHhHhj.sfffp HhJhHj..ssf. .hJhJ.......'),
         NASAL + R('H.hHhhHhj.j HhHhhHhhjhj hHhHhhHhHjJ HhhHhHhhjhJ hHhhHhHhhjJ HhJhHhJhHjJ .hJhJhJhJh.'))
GUARD['squad_cob'] = dict(GUARD['recruit_spear'], skin='tan', H=('ember', 3), head=BEARD)
GUARD['squad_ida'] = dict(GUARD['recruit_spear'], build='woman', skin='brown', H=('soot', 3), head=BOB)
GUARD['squad_wat'] = dict(GUARD['recruit_spear'], skin='fair', H=('hair', 3), head=LAD)
GUARD['squad_hild'] = dict(GUARD['recruit_shield'], skin='pale', H=('thatch', 4), drop=0, head=BRAID)
GUARD['squad_brun'] = dict(GUARD['recruit_shield'], skin='brown', H=('soot', 2), drop=0, head=BULL)
GUARD['squad_tuck'] = dict(GUARD['recruit_shield'], build='man', skin='fair', H=('flame', 1), drop=0, head=CURLS)
# The hood down, a band round the brow.
BAND = (R('...HHhhh... ..HHhhhhh.. .HHhhhhhhj. .rrrrrrrrr. .HsSSSSSsj. .Hfffffffj. .hf^fff^fj. .hfefffefj. ..pfffffp.. ...sfffs...'),
        R('...HHhhhh... .HHHhhhhhh.. HHhhhhhhhhj. rrrrrrrrrrr. rHhhhhjsSSS. HHhhhhhjfff. HHhhhjsff^f. HhhhfFssfeff Hhj..ssfffp. hhj.....ssf.'),
        R('...HHhhh... ..HHhhhhh.. .HHhhhhhhj. .rrrrrrrrr. .HhhhrrhhJ. .HhhhHhhjJ. ..hhHhhjJ.. ...hHhhJ... ....Hhh.... ....hhj....'))
front, side, back = GUARD['recruit_bow']['head']
GREY = (front[:-4] + R('XxzhhhFhhhzxz XxzhpfffphzxZ .xxhhhhhhxxZ. .Xxxhhhhjxzz. ....hhhj.....'), side[:-4] + R('zXxxxxzhHhfff .zxxxxzhhhhhp ..zxxxxhhhhj. .XXxxxxxhhj..'), back)
GUARD['squad_moss'] = dict(GUARD['recruit_bow'], skin='pale', H=('snow', 4), X=('leaf', 1), head=GREY)
GUARD['squad_lark'] = dict(GUARD['recruit_bow'], build='woman', skin='tan', H=('hair', 1), X=('leaf', 1), drop=0, head=BAND)
GUARD['squad_fen'] = dict(GUARD['recruit_bow'], skin='brown', H=('soot', 2), X=('leaf', 2))
