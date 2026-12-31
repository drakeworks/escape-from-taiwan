"""Before-and-after sheets: ba264.py <out.jpg> <title> [caption|before|after]..."""
import sys
from PIL import Image, ImageDraw, ImageFont
F='/home/claude/wt219/assets/Fonts/Overpass/Overpass-%s.ttf'
f1=ImageFont.truetype(F%'Bold',44); f2=ImageFont.truetype(F%'SemiBold',26); f3=ImageFont.truetype(F%'Bold',24)
W,H,G,M=1100,619,14,36
def sheet(out,title,rows):
    h=M+64+sum(H+44+18 for _ in rows)+M
    S=Image.new('RGB',(M*2+W*2+G,h),(14,20,18)); d=ImageDraw.Draw(S); y=M
    d.text((M,y),title,font=f1,fill=(240,246,242)); y+=64
    for cap,b,a in rows:
        for i,t in enumerate(('before','now')):
            d.text((M+i*(W+G),y+4),cap+', ',font=f2,fill=(200,214,206)); d.text((M+i*(W+G)+d.textlength(cap+', ',font=f2),y+4),t,font=f2,fill=((170,176,172),(70,214,140))[i])
        y+=40
        for i,p in enumerate((b,a)):
            im=Image.open(p).convert('RGB'); w,hh=im.size
            r=W/H
            if w/hh>r: c=int(hh*r); im=im.crop(((w-c)//2,0,(w-c)//2+c,hh))
            elif w/hh<r: c=int(w/r); im=im.crop((0,(hh-c)//2,w,(hh-c)//2+c))
            im=im.resize((W,H),Image.LANCZOS); x=M+i*(W+G); S.paste(im,(x,y))
        y+=H+22
    S.crop((0,0,S.width,y+M-10)).save(out,quality=88)
if __name__=='__main__':
    sheet(sys.argv[1],sys.argv[2],[a.split('|') for a in sys.argv[3:]])
