W=/tmp/claude-0/s/599889995537/scratchpad; P=/home/user/game-studio/project/characters/kitewake/vesna; cd $W; mkdir -p $P/base
cp tam-game/{shape,posing,toon}.py $P/base/
cp vesna/{vesna,clothes,emblems,build,cross,hairclothes,holes,lining,vform,vhead,vface,vbody,headform,thin}.py vesna/{emblems.pkl,vwidth.npy,vbody.npy,vesna_face_calm.png,vesna_face_caught.png} vh/{calm_head,caught_head}.png vesna/out/{vesna.glb,vesna_pilot.glb} $P/
sed -i "s#^for q in('tam','tam-game'):#sys.path.insert(1,os.path.join(HERE,'base'))#; /if os.path.isdir(os.path.join(HERE,'..',q))/d" $P/vesna.py
cp vh/reg.npy $P/; sed -i "s#'../vh/reg.npy'#'reg.npy'#; s#;pic.save('../_z.png')##" $P/emblems.py
cp nsheet.png $P/vesna-for-the-owner.png
grep -n "sys.path\|^import\|^from" $P/*.py | grep -v "numpy\|os,sys" | cut -c1-160
rm -rf proof; mkdir proof; cp -r $P proof/vesna; cd proof/vesna; rm -f *.glb; mkdir out; python3 vface.py >/dev/null 2>&1; for f in calm caught; do cmp vesna_face_$f.png $P/vesna_face_$f.png && echo face $f identical; done; python3 vesna.py parts && $W/blender/v/bin/python build.py out --far 2>&1 | grep -E "grips|rror"; for f in vesna vesna_pilot; do cmp out/$f.glb $P/$f.glb && echo $f identical; done; cd $W; rm -rf proof; python3 d42/glb.py $P/vesna_pilot.glb $P/vesna_pilot.glb | cut -c1-200; ls $P
