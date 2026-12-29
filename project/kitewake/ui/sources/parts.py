from cloth import cloth
C=dict
# title sail: one corner of a big sail, tied off to the right
cloth(1240,1080,[(-120,-170),(1180,64),(600,1230),(-120,1200)],[16,64,10,10],tips=[(1,215)],folds=1.0,seed=4,calm=(60,140,760,960,130,.08),
 seams=[((-20,392),(812,452),-8)],patches=[([(470,905),(566,890),(580,986),(482,1000)],(214,190,152,255))],grommets=True,out='parts/a_title.png')
# orange piece behind the chosen word
cloth(660,220,[(24,26),(616,14),(590,148),(32,156)],[4,3,4,3],base='#f2924a',shade='#d9a08c',folds=.35,seed=7,calm=(70,40,560,130,40,.06),hem=12,stitch='#ffe6c4',grommets=False,out='parts/a_pick.png',warm='#ffc78a')
# flight: two sail corners tied into the corners of the screen
cloth(470,260,[(-60,40),(392,78),(430,340),(-60,340)],[12,10,8,8],tips=[(1,58)],folds=.6,seed=9,calm=(0,60,350,260,40,.12),out='parts/a_left.png')
cloth(470,260,[(56,78),(530,40),(530,340),(40,340)],[12,8,8,10],tips=[(0,58)],folds=.6,seed=12,calm=(120,60,470,260,40,.12),out='parts/a_right.png')
cloth(800,220,[(-50,-60),(735,-60),(700,150),(-50,176)],[4,12,-7,6],folds=.55,seed=15,calm=(0,0,640,150,50,.1),grommets=False,out='parts/a_talk.png')
cloth(480,120,[(-50,16),(374,14),(352,80),(-50,84)],[3,5,3,3],folds=.3,seed=21,hem=10,grommets=False,out='parts/a_goal.png')
cloth(500,260,[(30,14),(470,14),(452,214),(250,164),(48,214)],[5,7,4,4,7],base='#c4281c',shade='#8f6a86',stitch='#ffd9bd',folds=.42,seed=17,calm=(60,30,440,140,40,.12),warm='#ff9a78',grommets=False,out='parts/a_warn.png')
cloth(190,110,[(20,14),(170,14),(163,62),(27,64)],[2,2,2,2],folds=.15,seed=3,hem=8,grommets=False,out='parts/a_tag.png')
# harbour: the sail hangs from the left again, narrower; the letter of the flight pinned on it
cloth(1000,1080,[(-120,-140),(900,110),(660,1240),(-120,1200)],[14,46,10,10],tips=[(1,170)],folds=1.0,seed=6,calm=(50,60,640,980,130,.08),seams=[((-20,540),(752,560),-6)],out='parts/a_side.png')
cloth(560,200,[(20,20),(540,14),(520,140),(28,146)],[4,3,4,3],base='#f2924a',shade='#d9a08c',folds=.35,seed=11,hem=12,stitch='#ffe6c4',calm=(60,36,480,130,36,.06),grommets=False,out='parts/a_pick2.png',warm='#ffc78a')
# pause and choosing: one wide sail from the top left and one from the bottom
cloth(1920,700,[(-100,-120),(1700,-120),(1480,560),(-100,640)],[10,40,-26,10],tips=[(2,170)],folds=1.0,seed=8,calm=(80,20,1300,470,150,.22),out='parts/a_wide.png')
