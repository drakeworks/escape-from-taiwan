import glob,os,subprocess,shutil
from PIL import Image,ImageDraw,ImageFont
F='/home/claude/wt219/assets/Fonts/Overpass/Overpass-%s.ttf'
f1=ImageFont.truetype(F%'Bold',26); f2=ImageFont.truetype(F%'SemiBold',20)
o='/tmp/mv/ba'; shutil.rmtree(o,True); os.makedirs(o); n=0
W,H=640,480
for name,cap in [('walker_1go','A walker, slowly'),('walker_2go','A walker, at his usual pace'),('kao_1go','Uncle Kao walking'),('runner_2go','A runner')]:
    a=sorted(glob.glob(f'/tmp/mv/old/{name}_*.jpg')); b=sorted(glob.glob(f'/tmp/mv/new/{name}_*.jpg')); print(name,len(a),len(b))
    for rep in range(2):
        for p,q in zip(a,b):
            S=Image.new('RGB',(W*2+8,H+52),(14,20,18)); d=ImageDraw.Draw(S)
            d.text((12,12),cap,font=f1,fill=(240,246,242)); d.text((W-80,16),'before',font=f2,fill=(170,176,172)); d.text((W*2-50,16),'now',font=f2,fill=(70,214,140))
            for i,f in enumerate((p,q)):
                im=Image.open(f); w,h=im.size; c=im.crop((int(w*.10),int(h*.20),int(w*.90),int(h*.80)+int(h*.20)))
                S.paste(im.resize((W,H),Image.LANCZOS),(i*(W+8),52))
            n+=1; S.save(f'{o}/{n:04d}.png')
subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','12','-i',o+'/%04d.png','-c:v','libx264','-pix_fmt','yuv420p','-crf','20','-vf','pad=ceil(iw/2)*2:ceil(ih/2)*2','/tmp/rev/movement_before_and_now.mp4'])
