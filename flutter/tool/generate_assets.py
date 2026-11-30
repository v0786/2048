"""Original geometric artwork; development-only Pillow dependency."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import json
root=Path(__file__).resolve().parents[1]
font='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
icon=Image.new('RGB',(1024,1024),'#101c25');d=ImageDraw.Draw(icon)
colors=['#cdece1','#65d9be','#91b7ed','#f4da79']
for i,text in enumerate(['2','4','8','16']):
 x=150+(i%2)*374;y=150+(i//2)*374
 d.rounded_rectangle((x,y,x+350,y+350),radius=64,fill=colors[i])
 d.text((x+175,y+175),text,anchor='mm',font=ImageFont.truetype(font,150),fill='#162e35')
store=root.parent/'docs/store';store.mkdir(parents=True,exist_ok=True)
icon.save(store/'app-icon-1024.png',optimize=True)
for density,n in {'mdpi':48,'hdpi':72,'xhdpi':96,'xxhdpi':144,'xxxhdpi':192}.items():
 icon.resize((n,n),Image.Resampling.LANCZOS).save(root/f'android/app/src/main/res/mipmap-{density}/ic_launcher.png')
assets=root/'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for entry in json.loads((assets/'Contents.json').read_text())['images']:
 if 'filename' in entry:
  n=round(float(entry['size'].split('x')[0])*float(entry['scale'].strip('x')))
  icon.resize((n,n),Image.Resampling.LANCZOS).save(assets/entry['filename'])
feature=Image.new('RGB',(1024,500),'#101c25');d=ImageDraw.Draw(feature)
feature.paste(icon.resize((340,340)),(640,80))
d.text((60,100),'LUMEN TILES',font=ImageFont.truetype(font,44),fill='#65d9be')
d.text((60,175),'2048',font=ImageFont.truetype(font,112),fill='#f1f5ef')
d.text((65,325),'Find your flow. One merge at a time.',font=ImageFont.truetype(font,23),fill='#cdece1')
feature.save(store/'feature-graphic-1024x500.png',optimize=True)
# Native launch image; original mark centered on a dark canvas.
for name,scale in [('LaunchImage.png',1),('LaunchImage@2x.png',2),('LaunchImage@3x.png',3)]:
 icon.resize((128*scale,128*scale)).save(root/'ios/Runner/Assets.xcassets/LaunchImage.imageset'/name)
